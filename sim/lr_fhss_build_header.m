function hdr_bits = lr_fhss_build_header(params, payload_len, hop_seq_id)
% Build LR-FHSS PHY header (encoded + interleaved)
%
% Output:
%   hdr_bits : column vector of bits (0/1), ready for frame builder

%% ---------------- Sync Word ----------------
% RP002 SyncWord = 0x2C0F7995 (32 bits)
syncword = uint32(hex2dec('2C0F7995'));
sync_bits = de2bi(syncword, 32, 'left-msb').';
sync_bits = sync_bits(:);

%% ---------------- PHDR fields ----------------
% PHDR layout (Semtech MAC):
% [ PayloadLen (8) | CR (2) | HopSeqID (9) | Reserved (5) ] = 24 bits

% Payload length (bytes)
pl_bits = de2bi(payload_len, 8, 'left-msb').';

% Coding rate
% 0 = 1/3 , 1 = 2/3
if strcmp(params.coding_rate,'1/3')
    cr_val = 0;
else
    cr_val = 1;
end
cr_bits = de2bi(cr_val, 2, 'left-msb').';

% Hop sequence ID (9 bits)
hop_bits = de2bi(hop_seq_id, 9, 'left-msb').';

% Reserved bits (set to zero)
res_bits = zeros(5,1,'uint8');

phdr_bits = [pl_bits; cr_bits; hop_bits; res_bits];

%% ---------------- CRC8 ----------------
crc8 = lr_fhss_crc8(phdr_bits);
crc_bits = de2bi(crc8, 8, 'left-msb').';

%% ---------------- Header bitstream ----------------
hdr_raw = [sync_bits; phdr_bits; crc_bits];

%% ---------------- Convolutional encode (1/2) ----------------
hdr_enc = lr_fhss_conv_encode_1_2(hdr_raw);

%% ---------------- Interleaving ----------------
% Header uses same interleaver block size = 48
hdr_bits = lr_fhss_payload_interleave(hdr_enc, 48);

end

%% CRC8 
function crc = lr_fhss_crc8(bits)
% CRC-8 used by LR-FHSS header
% Polynomial: x^8 + x^2 + x + 1 (0x07)
% Init: 0x00

crc = uint8(0);
poly = uint8(7);

bits = uint8(bits(:));

for k = 1:numel(bits)
    crc = bitxor(crc, bits(k));
    for i = 1:8
        if bitand(crc, 128)
            crc = bitxor(bitshift(crc,1), poly);
        else
            crc = bitshift(crc,1);
        end
    end
end
end

%% CONV ENCODER 1/2
function out_bits = lr_fhss_conv_encode_1_2(in_bits)
% LR-FHSS header convolutional encoder (rate 1/2)

% Generator polynomials (octal 13,15)
% G1 = 1011 , G2 = 1111

reg = zeros(4,1,'uint8');
in_bits = uint8(in_bits(:));
N = numel(in_bits);

out_bits = zeros(2*N,1,'uint8');
idx = 1;

for k = 1:N
    reg = [in_bits(k); reg(1:3)];

    b1 = mod(reg(1)+reg(2)+reg(4),2);
    b2 = mod(reg(1)+reg(2)+reg(3)+reg(4),2);

    out_bits(idx)   = b1;
    out_bits(idx+1) = b2;
    idx = idx + 2;
end
end
