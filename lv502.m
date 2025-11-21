%% LR-FHSS transmitter (chirp waveform) demo
% Run the PHY chain and synthesize a chirp-like LR-FHSS baseband signal.

clear;

%% Message
msg_bits = repmat([1 0 1 0], 1, 64).';

%% PHY configuration (1 kbps profile)
phyCfg.codeRate    = 1/3;          % or 1/6
phyCfg.interleaveN = 48;           % 48 for 1 kbps, 96 for 137 bps
phyCfg.bitsPerTone = 6;            % 6 bits per logical tone (64 active tones)
phyCfg.hopSeed     = uint16(12345);

%% Waveform configuration (chirp-based)
wfCfg.Fs      = 200e3;     % sample rate
wfCfg.BW      = 50e3;      % total LR-FHSS band modeled
wfCfg.Tsym    = 0.008;     % hop duration (8 ms)
wfCfg.useChirp = true;
wfCfg.chirpBW = 10e3;      % chirp sweep per hop
wfCfg.up      = true;      % up-chirp

% Generate chirp-based waveform and details via the shared helper
[tx_bb, details] = lr_fhss_tx_waveform(msg_bits, phyCfg, wfCfg);
Fs = wfCfg.Fs;  % for plotting helpers below

%% Display chain lengths for quick sanity checks
fprintf('Payload bits       : %d\n', numel(details.payload_bits));
fprintf('Whitened bits      : %d\n', numel(details.whitened_bits));
fprintf('Convolutional bits : %d\n', numel(details.conv_bits));
fprintf('Repetition bits    : %d\n', numel(details.rep_bits));
fprintf('Interleaved bits   : %d\n', numel(details.interleaved_bits));
fprintf('Tone symbols       : %d\n', numel(details.tone_idx));
fprintf('Physical tones     : %d\n', numel(details.physTone));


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


