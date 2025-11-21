function [tx, t_sym] = lr_fhss_waveform(physTone, Fs, BW, Tsym)
% physTone : vector of physical tone indices (0..Ntones-1)
% Fs       : sampling frequency (Hz)
% BW       : total occupied baseband bandwidth (Hz)
% Tsym     : symbol (hop) duration (s)
%
% tx       : column vector of complex baseband samples
% t_sym    : time axis for one symbol (0..Tsym)

    Ntones = 512;                      % LR-FHSS tone grid size
    df     = BW / Ntones;              % tone spacing
    Ns     = round(Tsym * Fs);         % samples per symbol

    t_sym  = (0:Ns-1).' / Fs;          % time vector for ONE symbol
    L      = length(physTone);
    tx     = zeros(L*Ns, 1);           % full waveform

    for k = 1:L
        % Map tone index to baseband frequency in [-BW/2, BW/2]
        f_k = -BW/2 + (double(physTone(k)) + 0.5) * df;

        % Complex exponential for this symbol
        sym = exp(1j*2*pi*f_k*t_sym);

        % (Optional) apply smooth window to reduce spectral splatter
        % win = hann(Ns);
        % sym = sym .* win;

        % Place into output buffer
        idx = (k-1)*Ns + (1:Ns);
        tx(idx) = sym;
    end
end
