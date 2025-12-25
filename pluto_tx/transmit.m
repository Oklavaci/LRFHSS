%% ---------------- Clean Start ----------------
clear; clc;
main;
%% ---------------- RF Parameters ----------------
fc      = 868e6;        % RF center (Hz)
Fs      = 1e6;          % Baseband sample rate (Hz)
txGain  = -20;          % dBFS (negative only!)


%% ---------------- Normalize waveform ----------------
tx_bb = tx_bb ./ max(abs(tx_bb));   % avoid DAC clipping
%tx_bb = 0.7 * tx_bb;                % extra margin (recommended)

%% ---------------- Ensure column vector ----------------
tx_bb = tx_bb(:);

%% ---------------- Pluto TX Object ----------------
tx = sdrtx('Pluto', ...
    'CenterFrequency', fc, ...
    'BasebandSampleRate', Fs, ...
    'Gain', txGain);

%% ---------------- Transmit ----------------
disp('Transmitting LR-FHSS waveform continuously...');
transmitRepeat(tx, tx_bb);

%% ---------------- Hold ----------------
disp('TX running. Press Ctrl+C to stop.');
while true
    pause(1);
end

%% ---------------- Cleanup ----------------
release(tx);
