%% ================= CLEAN START =================
clear; clc;
main;
%% ================= RF PARAMETERS =================
fc        = 868e6;
Fs        = 1e6;
txGain   = -15;
rxGain   = 0;

frameLen = 2048;
Nframes  = 2048;     % capture duration

%% ================= GENERATE LR-FHSS WAVEFORM =================

% Normalize for Pluto DAC
tx_bb = tx_bb ./ max(abs(tx_bb));
tx_bb = 0.5 * tx_bb;
tx_bb = tx_bb(:);

%% ================= CREATE PLUTO TX =================
tx = sdrtx('Pluto', ...
    'CenterFrequency', fc, ...
    'BasebandSampleRate', Fs, ...
    'Gain', txGain);

%% ================= CREATE PLUTO RX =================
rx = sdrrx('Pluto', ...
    'CenterFrequency', fc, ...
    'BasebandSampleRate', Fs, ...
    'SamplesPerFrame', frameLen, ...
    'GainSource', 'Manual', ...
    'Gain', rxGain, ...
    'OutputDataType', 'double');

%% ================= START TX =================
disp('Starting LR-FHSS TX...');
transmitRepeat(tx, tx_bb);

pause(0.5);  % allow TX to settle

%% ================= RX CAPTURE =================
disp('Capturing RX samples...');
rx_buf = complex(zeros(frameLen*Nframes,1));

idx = 1;
for k = 1:Nframes
    rx_frame = rx();
    rx_buf(idx:idx+frameLen-1) = rx_frame;
    idx = idx + frameLen;
end

disp('Capture complete.');

%% ================= STOP SDR =================
release(tx);
release(rx);

%% ================= NORMALIZE (FOR PLOTTING) =================
rx_buf = rx_buf ./ max(abs(rx_buf));

%% ================= SPECTROGRAM =================
figure;
spectrogram(rx_buf, ...
    1024, ...
    768, ...
    1024, ...
    Fs, ...
    'centered', ...
    'yaxis');

title('LR-FHSS TX → RX Spectrogram (Single Pluto)');
ylim([-200 200]);
colorbar;

