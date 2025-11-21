function x = padBitsForMapper(x, bitsPerTone)
    % Force column vector
    x = x(:);

    r = mod(length(x), bitsPerTone);
    if r ~= 0
        pad = bitsPerTone - r;
        x = [x; zeros(pad,1)];
    end
end
