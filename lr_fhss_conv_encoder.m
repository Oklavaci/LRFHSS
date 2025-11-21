function out = lr_fhss_conv_encoder(bits)
    % Convolutional encoder used in LR-FHSS (constraint length 5, rate 1/2)
    % G1 = 0x05 = 00101 (taps at [0 2])
    % G2 = 0x09 = 01001 (taps at [0 3])

    reg = zeros(5,1);   % shift register x[0] is newest

    out = zeros(2*length(bits),1);
    idx = 1;

    for k = 1:length(bits)
        % shift new bit in
        reg = [bits(k); reg(1:end-1)];

        % output bit 1 (G1)
        b1 = xor(reg(1), reg(3));        % taps 0 and 2
        
        % output bit 2 (G2)
        b2 = xor(reg(1), reg(4));        % taps 0 and 3

        out(idx)   = b1;
        out(idx+1) = b2;
        idx = idx + 2;
    end
end
