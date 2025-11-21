function out = lr_fhss_full_interleave(bits, N)
    out = zeros(size(bits));
    nb = length(bits)/N;

    for k = 1:nb
        block = bits((k-1)*N + (1:N));
        inter = lr_fhss_interleave(block, N);
        out((k-1)*N + (1:N)) = inter;
    end
end
