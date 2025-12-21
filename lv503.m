clear; clc;

%% ==========================================
%  INPUT: 64-bit test signal
% ===========================================
bits = randi([0 1], 64, 1);   % test vector


%% ==========================================
%  BLOCK 1: conv_encode_bits()
%  (simple rate-1/3 convolutional encoder)
% ===========================================
G = [7 5 3];     % example octal generators for K=3
K = 3;
reg = zeros(1,K);

coded = [];

for b = bits.'
    reg = [b reg(1:end-1)];
    out = zeros(1, length(G));
    for gi = 1:length(G)
        pattern = bitget(G(gi), 1:K);
        out(gi) = mod(sum(reg .* pattern), 2);
    end
    coded = [coded; out(:)];
end

coded_bits = coded(:);   % serialize


%% ==========================================
%  BLOCK 2: puncture_rate()
%  (example puncturing for rate ~2/3)
% ===========================================
puncture_pattern = [1 1 0];   % keep 1st&2nd, drop 3rd

punctured_bits = coded_bits(puncture_pattern(mod(0:length(coded_bits)-1,3)+1)==1);


%% ==========================================
%  BLOCK 3: interleave_bits()
%  (simple block interleaver)
% ===========================================
N = length(punctured_bits);
M = ceil(sqrt(N));
padded = [punctured_bits; zeros(M*M-N,1)];

mat = reshape(padded, M, M).';
interleaved_bits = mat(:);


%% ==========================================
%  BLOCK 4: bit_to_symbol_mapping()
%  (simple 6-bit → symbol mapping for 64 tone alphabet)
% ===========================================
bps = 6;
L = length(interleaved_bits);

pad = mod(-L, bps);  
interleaved_bits = [interleaved_bits; zeros(pad,1)];

symbols = bi2de(reshape(interleaved_bits, bps, []).', 'left-msb');  
Nsym = length(symbols);


%% ==========================================
%  BLOCK 5: symbol_to_tone_index()
%  (here tone index = symbol value directly)
% ===========================================
tone_idx = symbols;   % 0…63


%% ==========================================
%  BLOCK 6: generate_hopping_sequence()
%  (simple hop via permutation + modulo)
% ===========================================
seed = 1234;
rng(seed);
hop_seq = randperm(Nsym);

hopped_tones = tone_idx(hop_seq);


%% ==========================================
%  BLOCK 7: tone_to_frequency()
% ===========================================
df = 1.46e3;       % subcarrier spacing (Hz)
f0 = 0;            % baseband center

freqs = f0 + hopped_tones * df;   % per-symbol frequency


%% ==========================================
%  BLOCK 8: tone_waveform_generator()
% ===========================================
Fs = 200e3;          % baseband sampling rate
Tsym = 8e-3;         % symbol duration (8 ms)
Ns = round(Fs * Tsym);

tx = [];

for k = 1:Nsym
    t = (0:Ns-1).' / Fs;
    wave = exp(1j * 2*pi*freqs(k) * t);
    tx = [tx; wave];
end


%% ==========================================
%  BLOCK 9: concatenate_symbol_waveforms()
%  (already done by building tx[] sequentially)
% ===========================================
tx_bb = tx;


%% ==========================================
%  BLOCK 10: normalize_waveform()
% ===========================================
tx_bb = tx_bb ./ max(abs(tx_bb));


%% ==========================================
%  BLOCK 11: plot_time_domain()
% ===========================================
figure;
plot(real(tx_bb));
title('Time Domain (Real Part)');
xlabel('Samples'); ylabel('Amplitude');


%% ==========================================
%  BLOCK 12: plot_spectrogram()
% ===========================================
figure;
wlen = round(0.004 * Fs);
hop  = round(wlen/2);
nfft = 4096;

spectrogram(tx_bb, wlen, hop, nfft, Fs, 'centered','yaxis');
ylabel('Frequency (kHz)');
xlabel('Time (s)');
colormap turbo; colorbar;
