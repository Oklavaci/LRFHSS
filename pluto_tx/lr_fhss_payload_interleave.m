function out_bits = lr_fhss_payload_interleave(in_bits, Nblock)
% LR-FHSS payload interleaver (Semtech reference equivalent)
%
% Inputs:
%   in_bits : column vector of bits (0/1)
%   Nblock  : interleaver block size (48 or 96)
%
% Output:
%   out_bits : interleaved bit stream

    in_bits = uint8(in_bits(:));
    if any(in_bits > 1)
        error('Input must be binary bits');
    end

    L = numel(in_bits);

    if mod(L, Nblock) ~= 0
        error('Input length must be a multiple of Nblock');
    end

    nBlocks = L / Nblock;
    out_bits = zeros(L, 1, 'uint8');

    % Interleaver dimensions used by Semtech
    % 48  = 6 x 8
    % 96  = 8 x 12
    if Nblock == 48
        R = 6; C = 8;
    elseif Nblock == 96
        R = 8; C = 12;
    else
        error('Unsupported Nblock value');
    end

    idx = 1;

    for b = 1:nBlocks
        block = in_bits((b-1)*Nblock + (1:Nblock));

        % Fill matrix row-wise
        M = reshape(block, C, R).';   % R x C

        % Read column-wise
        out_bits(idx:idx+Nblock-1) = M(:);

        idx = idx + Nblock;
    end
end
