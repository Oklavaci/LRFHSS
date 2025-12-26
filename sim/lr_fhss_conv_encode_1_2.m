function out_bits = lr_fhss_conv_encode_1_2(in_bits, tail_biting)
% LR-FHSS convolutional encoder rate 1/2
% Supports tail-biting (used for header)
%
% Input:
%   in_bits     : binary vector (0/1)
%   tail_biting : true / false
% Output:
%   out_bits    : column vector, length = 2 * length(in_bits)

if nargin < 2
    tail_biting = false;
end

in_bits = uint8(in_bits(:));
N = numel(in_bits);

if any(in_bits > 1)
    error('Input must be binary');
end

% ------------------------------------------------------------
% Tail-biting initial state (memory = 4 bits)
% ------------------------------------------------------------
if tail_biting
    if N < 4
        error('Tail-biting requires at least 4 bits');
    end
    % Last 4 bits define the initial shift-register state
    s = uint8( ...
          bitshift(in_bits(N-3),3) + ...
          bitshift(in_bits(N-2),2) + ...
          bitshift(in_bits(N-1),1) + ...
          in_bits(N) );
else
    s = uint8(0);
end

% ------------------------------------------------------------
% Semtech lr_fhss_viterbi_1_2_table[16][2]
% ------------------------------------------------------------
T = uint8([
    0 3;
    1 2;
    3 0;
    2 1;
    2 1;
    3 0;
    1 2;
    0 3;
    3 0;
    2 1;
    0 3;
    1 2;
    1 2;
    0 3;
    2 1;
    3 0
]);

out_bits = zeros(2*N,1,'uint8');

% ------------------------------------------------------------
% Encode
% ------------------------------------------------------------
for k = 1:N
    u = in_bits(k);
    sym = T(double(s)+1, double(u)+1);

    % MSB-first
    out_bits(2*k-1) = bitget(sym, 2);
    out_bits(2*k)   = bitget(sym, 1);

    % Shift register update
    s = bitand(bitshift(s,1) + u, 15);
end
end
