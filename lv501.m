
%% Message
msg_bits = repmat([1 0 1 0], 1, 64).';

%% Source
%LR-FHSS PHY expects already-formed payload bits. Source encoding is not part of LRFHSS PHY
source_bits = msg_bits;

%% Whitening / Encryption
whitened_bits = lr_fhss_whiten(msg);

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
Fs   = 96e3;      % sample rate (Hz)
BW   = 10e3;      % total simulated bandwidth (Hz)
Tsym = 0.01;      % symbol (hop) duration (s)

[tx_bb, t_sym] = lr_fhss_waveform(physTone, Fs, BW, Tsym);

%% plots:
%figure; 
%plot(real(tx_bb));

 figure;
 pwelch(tx_bb,[],[],[],Fs,'centered');

figure;
spectrogram(tx_bb, 256, 200, 2048, Fs, 'centered','yaxis');
hold on;

% draw hop boundaries every Tsym seconds
Tsym = Th;   % symbol duration you used earlier
dur = length(tx_bb)/Fs;
for k = 0:Tsym:dur
    xline(k,'w:','LineWidth',1);
end

title('LR-FHSS Spectrogram with Hop Boundaries');
ylabel('Frequency (kHz)');
xlabel('Time (s)');
colormap turbo;


