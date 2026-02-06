% Transmit LoRa baseband (complex IQ) with USRP N2930 using SDRu
% Requires: Communications Toolbox Support Package for USRP Radio

% ---- LoRa waveform generation (your code) ----
rf_freq = 868.5e6;    % RF center frequency (USRP tuning), not used in baseband mod
sf = 7;
bw = 125e3;
fs = 1e6;           % baseband sample rate you will send to the USRP

phy = LoRaPHY(rf_freq, sf, bw, fs);
phy.has_header = 1;
phy.cr = 1;
phy.crc = 1;
phy.preamble_len = 8;

symbols = phy.encode(uint8((1:5)'));
tx = phy.modulate(symbols);        % complex baseband IQ @ fs = 1e6

% Optional: normalize amplitude to avoid DAC clipping
tx = tx ./ max(abs(tx)) * 0.7;

% Optional: add a short guard time of zeros between packets
guard_s = 5e-3;                    % 5 ms
tx = [tx; zeros(round(guard_s*fs),1)];

% Repeat packet to create a longer transmit buffer
tx = repmat(tx, 2, 1);

% ---- USRP N2930 transmitter configuration ----
% Pick a master clock rate that is an integer multiple of fs.
% Common: 20e6 -> interpolation = 20 for fs = 1e6.
mcr = 100e6;
interp = mcr / fs;
if abs(interp - round(interp)) > 1e-12
    error("MasterClockRate/fs must be integer. Current interp=%f", interp);
end
interp = round(interp);

radio = comm.SDRuTransmitter( ...
    'Platform',              'N200/N210/USRP2', ...  % N2930 is N-series (N200 family)
    'IPAddress',             '192.168.10.2', ...     % change to your USRP IP
    'CenterFrequency',       rf_freq, ...
    'MasterClockRate',       mcr, ...
    'InterpolationFactor',   interp, ...
    'Gain',                  3, ...                 % adjust as needed
    'ChannelMapping',        1, ...
    'TransportDataType',     'int16', ...            % typical for USRP
    'EnableBurstMode',       false);

% NOTE: If your support package expects a different Platform string for N2930,
% change 'Platform' accordingly (some installs use 'N200/N210/USRP2').

% ---- Transmit (continuous streaming) ----
% Stream frames repeatedly. Keep frame sizes moderate (e.g., 10k-100k samples).
frameLen = 20000;
numFrames = ceil(length(tx)/frameLen);
txPadded = [tx; zeros(numFrames*frameLen - length(tx), 1)];
txFrames = reshape(txPadded, frameLen, numFrames);

disp("Transmitting packets in burst mode... Press Ctrl+C to stop.");

underrunCount = 0;

while true
    for k = 1:numFrames
        underrun = radio(txFrames(:,k));   % true = last frame of burst
        underrunCount = underrunCount + double(underrun);
    end

    if underrunCount > 0
        fprintf("Underruns so far: %d\n", underrunCount);
        underrunCount = 0;
    end
end


% ---- Cleanup (won't run if you Ctrl+C; run manually after stopping) ----
% release(radio);