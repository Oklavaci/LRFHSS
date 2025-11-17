%% PARAMETERS
msg = 'Hello!';
fs  = 200e3;             % sampling rate
Th  = 0.01;              % hop duration (10 ms)
Ns  = fs*Th;             % samples per hop
df  = 5e3;               % subcarrier spacing (5 kHz)
hopSeq = [2 7 4 10 1 9]; % simple hop pattern

%% 1) BIT SOURCE
bytes = uint8(msg);
bits  = de2bi(bytes, 8, 'left-msb');
bits  = bits(:);

%% 2) SYMBOL MAPPING (BPSK)
symbols = 1 - 2*bits;    % 0→+1, 1→−1

%% 3) FHSS TONE GENERATION
idx = 1;
tx_bb = [];

for k = hopSeq
    % pick symbol (repeat last if needed)
    if idx > length(symbols)
        sym = 1;
    else
        sym = symbols(idx);
    end
    
    % tone frequency
    f = k*df;
    
    % tone for this hop
    t = (0:Ns-1)/fs;
    hopIQ = double(sym) * exp(1j*2*pi*f.*t);

    
    % append
    tx_bb = [tx_bb hopIQ];
    idx = idx + 1;
end

%% 4) NORMALIZE
tx_bb = tx_bb ./ max(abs(tx_bb));

%% 5) VISUALIZE
figure; plot(real(tx_bb)); title('FHSS Time-Domain (Real)');
figure; pwelch(tx_bb, [], [], [], fs, 'centered'); title('FHSS Spectrum');
figure; spectrogram(tx_bb, 1024, 768, 1024, fs, 'yaxis'); title('FHSS Spectrogram');
