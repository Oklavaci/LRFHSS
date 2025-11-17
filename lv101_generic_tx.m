%% PARAMETERS
msg = 'Hello!';          % fixed message for all experiments
M   = 16;                % QAM order
Rs  = 20e3;              % symbol rate
fs  = 200e3;             % sampling rate
span = 6;                % RRC filter span
rolloff = 0.35;

%% 1) BIT SOURCE
bytes = uint8(msg);                  % ASCII bytes
bits  = de2bi(bytes, 8, 'left-msb'); % 8 bits per char
bits  = bits(:);                     % column vector

%% 2) MODULATION MAPPING
k = log2(M);
symbols = qammod(bits2int(bits,k), M, 'UnitAveragePower', true);

%% 3) PULSE SHAPING (RRC)
rrc = rcosdesign(rolloff, span, fs/Rs);
tx_bb = upfirdn(symbols, rrc, fs/Rs);   % complex baseband

%% 4) NORMALIZE
tx_bb = tx_bb ./ max(abs(tx_bb));

%% 5) VISUALIZATION
figure; plot(real(tx_bb)); title('Time-Domain IQ (Real)');
figure; pwelch(tx_bb, [], [], [], fs, 'centered'); title('Spectrum');
figure; spectrogram(tx_bb, 64, 2, 64, fs, 'yaxis');

%% ---- helper ----
function out = bits2int(b, k)
    b = b(:);
    b = b(1:floor(numel(b)/k)*k);
    b = reshape(b, k, []).';
    out = bi2de(b, 'left-msb');
end
