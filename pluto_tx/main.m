%% main.m
clear; clc;

%% -------- Load parameters --------
lr_fhss_params;    

%% -------- Payload --------
payload_bits  = repmat([1; 0], 32, 1);           % 101010...
payload_bits = payload_bits(:);

% padding if payload length is not multiple of 8
rem = mod(numel(payload_bits), 8);
if rem ~= 0
    payload_bits = [payload_bits; zeros(8-rem,1,'uint8')];
end

payload_bytes = uint8(reshape(payload_bits,8,[]).');
payload_bytes = uint8(bi2de(payload_bytes,'left-msb'));

% hop sequence ID (random in valid range)
hop_sequence_id = randi([0, params.num_hop_seq-1]); % any value < params.num_hop_seq

%% -------- Build LR-FHSS frame --------
[tx_tones, frame] = lr_fhss_build_frame( ...
            params, ...
            hop_sequence_id, ...
            payload_bytes );

%% -------- Generate waveform --------
Fs = 1e6;   % sample rate (>= hopping BW)
tx_bb = lr_fhss_generate_waveform(frame, params, Fs);

%% -------- Visualization --------
figure;
spectrogram(tx_bb, 1024, 768, 4096, Fs, 'centered','yaxis');
ylim([-200 200]);
title('LR-FHSS TX Spectrogram');
xlabel('Time (s)');
ylabel('Frequency (kHz)');
colormap turbo; colorbar;
