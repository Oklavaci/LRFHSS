function [tx, t_sym] = lr_fhss_chirp_waveform(physTone, Fs, BW, Tsym, chirpBW, up)
% physTone : vector of physical tone indices (0..Ntones-1)
% Fs       : sampling rate [Hz]
% BW       : total LR-FHSS band [Hz] (e.g. 137e3 or 336e3 etc.)
% Tsym     : hop (symbol) duration [s]
% chirpBW  : bandwidth swept by each chirp [Hz] (<= BW)
% up       : 1 for up-chirp, -1 for down-chirp
%
% tx       : complex baseband signal
% t_sym    : time vector for ONE symbol

    if nargin < 6, up = 1; end
    if nargin < 5 || isempty(chirpBW), chirpBW = BW; end

    Ntones = 512;                 % logical LR-FHSS tone grid
    df     = BW / Ntones;         % tone spacing
    Ns     = round(Fs*Tsym);      % samples per symbol
    t_sym  = (0:Ns-1).' / Fs;     % time vector for ONE symbol
    L      = numel(physTone);

    % chirp rate (Hz/s), sign chooses up/down
    kappa  = up * chirpBW / Tsym;

    tx = zeros(L*Ns,1);

    for k = 1:L
        % center frequency of this tone (within [-BW/2, +BW/2])
        f_center = -BW/2 + (double(physTone(k)) + 0.5)*df;

        % make the chirp sweep symmetrically around f_center
        f_start = f_center - chirpBW/2;

        % instantaneous phase: phi(t) = 2π (f_start t + 0.5 kappa t^2)
        phi = 2*pi*(f_start*t_sym + 0.5*kappa*t_sym.^2);

        sym = exp(1j*phi);

        % (optional) apply a window to smooth symbol edges
        % win = hann(Ns);
        % sym = sym .* win;

        idx = (k-1)*Ns + (1:Ns);
        tx(idx) = sym;
    end

    % Normalize
    tx = tx ./ max(abs(tx));
end
