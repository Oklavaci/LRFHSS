%% PARAMETERS
M  = 16;                 % QAM order
Rs = 20e3;               % symbol rate
fs = 200e3;              % sampling rate
span = 6;                % RRC filter span
rolloff = 0.35;

%% 1) BIT SOURCE
Nbits = 2000;
bits  = randi([0 1], Nbits, 1);

%% 2) MODULATION MAPPING
symbols = qammod(bits2int(bits, log2(M)), M, 'UnitAveragePower', true);

%% 3) PULSE SHAPING
rrc = rcosdesign(rolloff, span, fs/Rs);
tx_bb = upfirdn(symbols, rrc, fs/Rs);     % baseband IQ

%% 4) NORMALIZE
tx_bb = tx_bb ./ max(abs(tx_bb));

%% 5) VISUALIZATION
figure; plot(real(tx_bb)); title('Time-Domain Signal');
figure; pwelch(tx_bb, [], [], [], fs, 'centered');

%% HELPER: bits→integer
function out = bits2int(b, k)
    b = b(:);
    b = b(1:floor(numel(b)/k)*k);
    b = reshape(b, k, []).';
    out = bi2de(b, 'left-msb');
end
