function out = lr_fhss_interleave(bits, N)
    % bits: column vector of length N
    % N: block size (48 for 1kbps, 96 for 137 bps)

    if length(bits) ~= N
        error('Input block size does not match interleaver size.');
    end

    out = zeros(size(bits));
    
    for i = 0:N-1
        pi = mod(17*i + 3*i*i, N);   % permutation index
        out(pi+1) = bits(i+1);
    end
end
