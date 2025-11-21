
%% Message
msg_bits = repmat([1 0 1 0], 1, 64).';

%% PHY configuration (1 kbps profile)
phyCfg.codeRate    = 1/3;          % or 1/6
phyCfg.interleaveN = 48;           % 48 for 1 kbps, 96 for 137 bps
phyCfg.bitsPerTone = 6;            % 6 bits per logical tone (64 active tones)
phyCfg.hopSeed     = uint16(12345);

%% Waveform configuration
wfCfg.Fs   = 96e3;      % sample rate (Hz)
wfCfg.BW   = 10e3;      % total simulated bandwidth (Hz)
wfCfg.Tsym = 0.01;      % symbol (hop) duration (s)

% Generate full waveform and details via the shared helper
[tx_bb, details] = lr_fhss_tx_waveform(msg_bits, phyCfg, wfCfg);
Fs   = wfCfg.Fs;   % for plotting helpers below
Tsym = wfCfg.Tsym;

%% plots:
%figure;
%plot(real(tx_bb));

 figure;
 pwelch(tx_bb,[],[],[],Fs,'centered');

figure;
spectrogram(tx_bb, 256, 200, 2048, Fs, 'centered','yaxis');
hold on;

% draw hop boundaries every Tsym seconds
dur = length(tx_bb)/Fs;
for k = 0:Tsym:dur
    xline(k,'w:','LineWidth',1);
end

title('LR-FHSS Spectrogram with Hop Boundaries');
ylabel('Frequency (kHz)');
xlabel('Time (s)');
colormap turbo;


