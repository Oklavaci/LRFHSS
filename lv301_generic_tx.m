%% PARAMETERS (LR-FHSS style)
msg = 'Hello!';
fs  = 200e3;            % sampling rate
Th  = 0.008;            % hop duration (~8 ms typical)
Ns  = fs*Th;

df  = 1460;             % LR-FHSS subcarrier spacing (1.46 kHz)
Ntones = 48;            % tone grid example

%% 1) BIT SOURCE
bytes = uint8(msg);
bits  = de2bi(bytes, 8, 'left-msb'); 
bits  = bits(:);

%% 2) CONVOLUTIONAL CODING (rate 1/3, simple)
trellis = poly2trellis(7, [133 171 165]);
coded  = convenc(bits, trellis);

%% 3) INTERLEAVER (simple block interleave)
intBits = reshape(coded, [], 1);
intBits = intBits(randperm(numel(intBits)));   % random interleave

%% 4) TONE MAPPING (LR-FHSS style: bits → tone index)
% map groups of 6 bits → tone index (0..63) then clamp to grid (0..47)
k = 6;
L = floor(numel(intBits)/k);
bitGroups = reshape(intBits(1:L*k), k, []).';
toneIdx = bi2de(bitGroups, 'left-msb');
toneIdx = mod(toneIdx, Ntones);   % restrict to tone grid

%% 5) HOPPING SEQUENCE (deterministic LR-FHSS-like)
% rotate tone indices to create hop pattern
hopSeqLen = length(toneIdx);
hopSeq = toneIdx(1:hopSeqLen);

%% 6) TONE SYNTHESIS PER HOP
tx_bb = [];
for h = 1:hopSeqLen
    f = double(hopSeq(h)) * df;            % LR-FHSS narrow subcarrier
    t = (0:Ns-1)/fs;
    hopIQ = exp(1j*2*pi*f.*t);
    tx_bb = [tx_bb hopIQ];
end

%% 7) NORMALIZE
tx_bb = tx_bb ./ max(abs(tx_bb));

%% 8) VISUALIZATION
figure;
spectrogram(tx_bb, 1024, 768, 1024, fs, 'yaxis');
title('LR-FHSS Style Spectrogram');

figure;
pwelch(tx_bb, [], [], [], fs, 'centered');
title('LR-FHSS Style Spectrum');
