% --- LoRaWAN PHYPayload bytes ---
phyPayload = lorawan_uplink_phypayload_unconfirmed( ...
    '42BABA42', ...                         % DevAddr (example)
    '00112233445566778899AABBCCDDEEFF', ... % NwkSKey (example)
    '0102030405060708090A0B0C0D0E0F10', ... % AppSKey (example)
    1, ...                                  % FCnt
    uint8(1), ...                           % FPort
    uint8([1 2 3 4 5]) ...                   % FRMPayload (plaintext)
);

% --- Your LoRaPHY (must match gateway channel/DR) ---
rf_freq = 868.5e6;
sf = 11; bw = 125e3; fs = 1e6;

phy = LoRaPHY(rf_freq, sf, bw, fs);
phy.has_header = 1;
phy.cr  = 1;        % 4/5
phy.crc = 1;
phy.preamble_len = 8;

symbols = phy.encode(uint8(phyPayload(:)));
tx    = phy.modulate(symbols);

tx = tx ./ max(abs(tx)) * 0.7;

% Optional: add a short guard time of zeros between packets
guard_s = 5e-2;                    % 5 ms
tx = [tx; zeros(round(guard_s*fs),1)];

% Repeat packet to create a longer transmit buffer
tx = repmat(tx, 2, 1);

% ---- USRP N2930 transmitter configuration ----
% Pick a master clock rate that is an integer multiple of fs.
% Common: 20e6 -> interpolation = 20 for fs = 1e6.
mcr = 100e6;
interp = mcr / fs;
if abs(interp - round(interp)) > 1e-12
    error("MasterClockRate/fs must be integer. Current interp=%f", interp);
end
interp = round(interp);

radio = comm.SDRuTransmitter( ...
    'Platform',              'N200/N210/USRP2', ...  % N2930 is N-series (N200 family)
    'IPAddress',             '192.168.10.2', ...     % change to your USRP IP
    'CenterFrequency',       rf_freq, ...
    'MasterClockRate',       mcr, ...
    'InterpolationFactor',   interp, ...
    'Gain',                  3, ...                 % adjust as needed
    'ChannelMapping',        1, ...
    'TransportDataType',     'int16', ...            % typical for USRP
    'EnableBurstMode',       false);

% NOTE: If your support package expects a different Platform string for N2930,
% change 'Platform' accordingly (some installs use 'N200/N210/USRP2').

% ---- Transmit (continuous streaming) ----
% Stream frames repeatedly. Keep frame sizes moderate (e.g., 10k-100k samples).
frameLen = 20000;
numFrames = ceil(length(tx)/frameLen);
txPadded = [tx; zeros(numFrames*frameLen - length(tx), 1)];
txFrames = reshape(txPadded, frameLen, numFrames);

disp("Transmitting packets in burst mode... Press Ctrl+C to stop.");

underrunCount = 0;

while true
    for k = 1:numFrames
        underrun = radio(txFrames(:,k));   % true = last frame of burst
        underrunCount = underrunCount + double(underrun);
    end

    if underrunCount > 0
        fprintf("Underruns so far: %d\n", underrunCount);
        underrunCount = 0;
    end
end


% ---- Cleanup (won't run if you Ctrl+C; run manually after stopping) ----
% release(radio);




function [phyPayload] = lorawan_uplink_phypayload_unconfirmed( ...
    devAddr_hex, nwkSKey_hex, appSKey_hex, fCnt, fPort, frmPayload)

% LoRaWAN 1.0.x: Unconfirmed Data Up
% Outputs PHYPayload = MHDR | MACPayload | MIC
% MACPayload = FHDR | FPort | FRMPayload(enc)
% FHDR = DevAddr(LSB) | FCtrl | FCnt(LSB) | FOpts

devAddr = hex2u8_le(devAddr_hex);      % 4 bytes, little-endian
nwkSKey = hex2u8(nwkSKey_hex);         % 16 bytes
appSKey = hex2u8(appSKey_hex);         % 16 bytes

if ~isa(frmPayload,'uint8'); frmPayload = uint8(frmPayload); end
if ~isa(fPort,'uint8'); fPort = uint8(fPort); end
fCnt16 = uint16(fCnt);                 % LoRaWAN frame counter (LSB 16 used on air)
fCntBytes = typecast(fCnt16,'uint8');  % little-endian [LSB MSB]

% --- MHDR ---
MHDR = uint8(hex2dec('40'));           % 0x40 = Unconfirmed Data Up

% --- FHDR ---
FCtrl = uint8(0);                      % ADR/ACK/FPending/FOptsLen=0
FOpts = uint8([]);                     % empty
FHDR  = [devAddr; FCtrl; fCntBytes(:); FOpts(:)];

% --- Encrypt FRMPayload ---
dirUp = uint8(0);                      % uplink = 0
if fPort == 0
    sKey = nwkSKey;                    % FPort=0 uses NwkSKey
else
    sKey = appSKey;                    % FPort>0 uses AppSKey
end
frmPayloadEnc = lorawan_encrypt_frm(sKey, devAddr, dirUp, fCnt16, frmPayload);

MACPayload = [FHDR; fPort; frmPayloadEnc];

% --- MIC (AES-CMAC with NwkSKey) ---
msg = [MHDR; MACPayload];
mic = lorawan_mic(nwkSKey, devAddr, dirUp, fCnt16, msg);  % 4 bytes

phyPayload = [msg; mic];

end

%% Helpers

function u = hex2u8(hexstr)
hexstr = upper(regexprep(hexstr,'[^0-9A-F]',''));
assert(mod(numel(hexstr),2)==0, 'Hex must have even length');
u = uint8(sscanf(hexstr,'%2x').');
end

function u = hex2u8_le(hexstr)
u = hex2u8(hexstr);
assert(numel(u)==4,'DevAddr must be 4 bytes');
u = flipud(u(:)); % input as big-endian hex; LoRaWAN air uses little-endian
end

function out = lorawan_encrypt_frm(key16, devAddrLE, dir, fCnt16, payload)
% LoRaWAN payload encryption (CTR-like) per spec

payload = uint8(payload(:));   % force column
out     = payload;             % column

if isempty(payload)
    return;
end

nBlocks = ceil(numel(payload)/16);

for i = 1:nBlocks
    Ai = uint8(zeros(16,1));
    Ai(1)    = 1;
    Ai(6)    = uint8(dir);
    Ai(7:10) = uint8(devAddrLE(:));

    fCnt32   = uint32(fCnt16);
    fCntB    = typecast(fCnt32,'uint8');   % 4 bytes little-endian
    Ai(11:14)= fCntB(:);

    Ai(16)   = uint8(i);

    Si = uint8(aes128_ecb_encrypt(key16, Ai)); % 16x1

    idx1 = (i-1)*16 + 1;
    idx2 = min(i*16, numel(payload));
    L    = idx2 - idx1 + 1;

    ks = Si(1:L); % column Lx1
    out(idx1:idx2) = bitxor(payload(idx1:idx2), ks);
end
end


function mic4 = lorawan_mic(nwkSKey, devAddrLE, dir, fCnt16, msg)
% MIC = first 4 bytes of CMAC(NwkSKey, B0|msg)
len = uint8(numel(msg)); % LoRaWAN uses 1 byte length in B0 (fits typical frames)

B0 = uint8(zeros(16,1));
B0(1)  = hex2dec('49');
B0(6)  = dir;
B0(7:10) = devAddrLE(:);
fCnt32 = uint32(fCnt16);
fCntBytes = typecast(fCnt32,'uint8');
B0(11:14) = fCntBytes(:);
B0(16) = len;

cm = aes128_cmac(nwkSKey, [B0; msg(:)]);
mic4 = cm(1:4);
end

function tag = aes128_cmac(key16, msg)
% NIST SP 800-38B CMAC with AES-128
% msg: uint8 column

msg = msg(:);
constRb = uint8(hex2dec('87'));

L  = aes128_ecb_encrypt(key16, uint8(zeros(16,1)));
K1 = leftshift1(L); if bitget(L(1),8) ~= 0, K1(16) = bitxor(K1(16), constRb); end
K2 = leftshift1(K1); if bitget(K1(1),8) ~= 0, K2(16) = bitxor(K2(16), constRb); end

n = ceil(max(1,numel(msg))/16);
isComplete = (numel(msg) > 0) && (mod(numel(msg),16)==0);

if isComplete
    last = bitxor(msg(end-15:end), K1);
    M = msg(1:end-16);
else
    % pad: 0x80 then zeros
    r = mod(numel(msg),16);
    if numel(msg)==0, r = 0; end
    block = uint8(zeros(16,1));
    if numel(msg)>0
        block(1:r) = msg(end-r+1:end);
    end
    block(r+1) = uint8(128);
    last = bitxor(block, K2);
    M = msg(1:max(0,numel(msg)-r));
end

X = uint8(zeros(16,1));
for i = 1:(n-1)
    Mi = M((i-1)*16+1:i*16);
    X = aes128_ecb_encrypt(key16, bitxor(X, Mi));
end
tag = aes128_ecb_encrypt(key16, bitxor(X, last));
end

function y = leftshift1(x)
% shift 128-bit big-endian block left by 1
x = x(:);
y = uint8(zeros(16,1));
carry = 0;
for i = 16:-1:1
    b = x(i);
    y(i) = bitshift(b,1) + carry;
    carry = bitshift(b,-7); % MSB becomes next carry
end
end

function c = aes128_ecb_encrypt(key16, block16)
% AES-128 ECB single-block, Java crypto
key16 = key16(:).';   block16 = block16(:).';
assert(numel(key16)==16 && numel(block16)==16);

import javax.crypto.Cipher
import javax.crypto.spec.SecretKeySpec

cipher = Cipher.getInstance('AES/ECB/NoPadding');
keyObj = SecretKeySpec(int8(key16), 'AES');
cipher.init(Cipher.ENCRYPT_MODE, keyObj);

out = cipher.doFinal(int8(block16));
c = uint8(typecast(out,'uint8')).';
c = c(:);
end
