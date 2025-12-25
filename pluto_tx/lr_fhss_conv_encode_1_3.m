function [out_bits, final_state] = lr_fhss_conv_encode_1_3(in_bits, init_state)
% LR-FHSS convolutional encoder (rate 1/3) using Semtech viterbi 1/3 table
% Input:
%   in_bits    : column/row vector of {0,1}
%   init_state : optional, integer 0..63 (default 0)
% Output:
%   out_bits   : column vector of length 3*length(in_bits)
%   final_state: integer 0..63

    if nargin < 2
        init_state = 0;
    end

    in_bits = uint8(in_bits(:));
    if any(in_bits > 1)
        error('in_bits must be a binary vector (0/1).');
    end
    if init_state < 0 || init_state > 63 || init_state ~= floor(init_state)
        error('init_state must be an integer in [0..63].');
    end

    % Semtech lr_fhss_viterbi_1_3_table[64][2]
    % Column 1: output symbol if input bit = 0
    % Column 2: output symbol if input bit = 1
    T = uint8([
        0 7; 3 4; 7 0; 4 3; 6 1; 5 2; 1 6; 2 5;
        1 6; 2 5; 6 1; 5 2; 7 0; 4 3; 0 7; 3 4;
        4 3; 7 0; 3 4; 0 7; 2 5; 1 6; 5 2; 6 1;
        5 2; 6 1; 2 5; 1 6; 3 4; 0 7; 4 3; 7 0;
        7 0; 4 3; 0 7; 3 4; 1 6; 2 5; 6 1; 5 2;
        6 1; 5 2; 1 6; 2 5; 0 7; 3 4; 7 0; 4 3;
        3 4; 0 7; 4 3; 7 0; 5 2; 6 1; 2 5; 1 6;
        2 5; 1 6; 5 2; 6 1; 4 3; 7 0; 3 4; 0 7
    ]);

    N = numel(in_bits);
    out_bits = zeros(3*N, 1, 'uint8');

    s = uint8(init_state);

    for k = 1:N
        u = in_bits(k);            % 0 or 1
        sym = T(double(s)+1, double(u)+1);  % 0..7 (3-bit symbol)

        % Convert symbol (0..7) to 3 bits, MSB-first
        out_bits(3*k-2) = bitget(sym, 3);
        out_bits(3*k-1) = bitget(sym, 2);
        out_bits(3*k)   = bitget(sym, 1);

        % Next state (shift in input bit)
        s = bitand( bitshift(s, 1) + u, 63 );  % & 0x3F
    end

    final_state = double(s);
end
