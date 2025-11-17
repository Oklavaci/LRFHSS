%% PARAMETERS (EU868 LR-FHSS)
msg = 'Hello!';
fs        = 200e3;          % sample rate
Th        = 0.008;          % hop = 8 ms
Ns        = fs*Th;
df        = 1460;           % EU LR-FHSS subcarrier spacing
Ntones    = 48;             % EU LR-FHSS tone grid
blkBits   = 192;            % LR-FHSS block payload bits
preTones  = [3 12 25 31 9 44 17 28 11 7 39 22]; % LR-FHSS preamble

%% 1) MESSAGE → BITSTREAM
bits = reshape(de2bi(uint8(msg),8,'left-msb').',[],1);

%% 2) FULL LR-FHSS FEC (Convolutional Code K=5, G=[23 33])
trellis = poly2trellis(5, [23 33]); 
coded  = convenc(bits, trellis);

%% 3) INTERLEAVER (LR-FHSS block interleave)
coded = coded(:);
Nblk  = blkBits;
%% LR-FHSS block sizing FIX (small payload support)
if numel(coded) < blkBits
    blkBits_eff = numel(coded);       % effective block size
else
    blkBits_eff = blkBits;
end

% take exactly one block
coded = coded(1:blkBits_eff);

% interleave this block
coded = coded(randperm(blkBits_eff));


%% ensure enough bits for at least one 6-bit group
if numel(payloadBits) < 6
    payloadBits = [payloadBits; zeros(6 - numel(payloadBits), 1)];
end

%% now group safely
payloadBits = coded(:);
L = floor(numel(payloadBits)/6);

grp = reshape(payloadBits(1:6*L),6,[]).';
toneIdx = mod(bi2de(grp,'left-msb'), Ntones);


%% 4) TONE MAPPING (6-bit → tone index)
payloadBits = coded.';
payloadBits = payloadBits(:);
L = floor(numel(payloadBits)/6);
grp = reshape(payloadBits(1:6*L),6,[]).';
toneIdx = mod(bi2de(grp,'left-msb'), Ntones);

%% 5) BUILD FULL HOP SEQUENCE (preamble + payload)
hopSeq = [preTones toneIdx.'];

%% 6) TONE SYNTHESIS
tx_bb = [];
t = (0:Ns-1)/fs;
for h = 1:length(hopSeq)
    f = double(hopSeq(h))*df;
    tx_bb = [tx_bb exp(1j*2*pi*f.*t)];
end

%% 7) NORMALIZE
tx_bb = tx_bb ./ max(abs(tx_bb));

%% 8) SPECTROGRAM
figure;
spectrogram(tx_bb,1024,768,1024,fs,'yaxis');
title('FULL LR-FHSS Spectrogram');
