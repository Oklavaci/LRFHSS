clear;
%% Message
msg_bits = repmat([1 0 1 0], 1, 64).';

%% Source
%LR-FHSS PHY expects already-formed payload bits. Source encoding is not part of LRFHSS PHY
source_bits = msg_bits;
    
%% Whitening / Encryption
whitened_bits = lr_fhss_whiten(source_bits);

%% Convolutional Encoding (rate 1/2, K=5)
conv_bits = lr_fhss_conv_encoder(whitened_bits);

%% Repetition
CR = 1/3;    % or 1/6
rep_bits = lr_fhss_repetition(conv_bits, CR);

%% Interleaving
Nblock = 48;     % 1 kbps mode
% Nblock = 96;   % 137 bps mode
interleaved_bits = lr_fhss_full_interleave(rep_bits, Nblock);

%% Tone Mapping (bits → tone indices)
% Ensure bit length divisible by bitsPerTone
rembits = mod(length(interleaved_bits), bitsPerTone);

if rembits ~= 0
    pad = bitsPerTone - rembits;     % how many bits to add
    interleaved_bits = padBitsForMapper(interleaved_bits, bitsPerTone);
end

bitsPerTone = 6;      % 1kbps mode (64 active tones)
tone_idx = lr_fhss_mapper(interleaved_bits, bitsPerTone);

%% Hopping
hopSeed = uint16(12345);   % placeholder, normally from DevAddr+FCnt
physTone = lr_fhss_hopping(tone_idx, hopSeed);

%% Waveform generation (baseband I/Q)
Fs    = 200e3;      % example
BW    = 50e3;       % total simulated LR-FHSS band
Tsym  = 0.008;      % 8 ms hop
chirpBW = 10e3;     % each chirp sweeps 10 kHz inside BW
up    = 1;          % up-chirp

[tx_bb, t_sym] = lr_fhss_chirp_waveform(physTone, Fs, BW, Tsym, chirpBW, up);


%% plots:
%figure; 
%plot(real(tx_bb));

 figure;
 pwelch(tx_bb,[],[],[],Fs,'centered');

figure;
wlen = round(0.004 * Fs);
hop  = round(0.75 * wlen);
nfft = 4096;
spectrogram(tx_bb, wlen, hop, nfft, Fs, 'centered','yaxis');
title('LR-FHSS-like Chirp Spectrogram');
ylabel('Frequency (kHz)');
xlabel('Time (s)');
colormap turbo; colorbar;


