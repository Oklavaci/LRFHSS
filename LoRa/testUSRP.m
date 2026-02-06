% USRP-2930 (N210-class) basic TX/RX test at 868 MHz
% Requires: Communications Toolbox Support Package for USRP Radio
% Notes:
% - Set IP to your USRP (commonly 192.168.10.2)
% - Use a dummy load or appropriate attenuation when looping TX->RX

clear; clc;

%% User params
usrpIP      = '192.168.10.2';
fc          = 868e6;        % center frequency
fs          = 1e6;          % baseband sample rate (Hz)
txGain      = 0;           % dB (adjust)
rxGain      = 20;           % dB (adjust)
frameLen    = 4096;         % samples per frame

%% Build a simple complex tone (test waveform)
fTone = 50e3;                                % 50 kHz tone in baseband
n = (0:frameLen-1).';
txFrame = 0.3 * exp(1j*2*pi*fTone*n/fs);     % amplitude 0.3 to avoid clipping

%% Create SDR objects
tx = comm.SDRuTransmitter( ...
    'Platform',            'N200/N210/USRP2', ...
    'IPAddress',           usrpIP, ...
    'CenterFrequency',     fc, ...
    'MasterClockRate',     100e6, ...         % typical; adjust if needed
    'InterpolationFactor', round(100e6/fs), ...
    'Gain',                txGain, ...
    'ChannelMapping',      1);


%% Quick sanity checks
fprintf('TX: fc=%.3f MHz, fs=%.3f MS/s, interp=%d\n', fc/1e6, fs/1e6, tx.InterpolationFactor);




%% Run: start TX (continuous) and observe RX
% Many USRPs transmit continuously as long as you keep calling the TX object.
% This loop sends repeated frames and reads RX frames.
numIters = 2000;
for k = 1:numIters
    % Transmit one frame
    underrun = tx(txFrame);
    if underrun
        % If you see underruns, reduce fs or CPU load
        % fprintf('TX underrun at iter %d\n', k);
    end
end

%% Cleanup
release(tx);
disp('Done.');
