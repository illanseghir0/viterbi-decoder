function trellis = conv_trellis(constraint_length, generators)
% Trellis of a feedforward rate-1/n convolutional code, same fields and conventions as
% poly2trellis (Communications Toolbox), so the project runs on plain MATLAB.
% Example: conv_trellis(3, [5 7]) for the (5,7)_8 code. Generators are given in octal.
    m = constraint_length - 1;            % memory
    n = numel(generators);
    taps = zeros(n, constraint_length);   % tap j applies to [u, most recent ... oldest state bit]
    for j = 1:n
        taps(j, :) = bitget(base2dec(num2str(generators(j)), 8), constraint_length:-1:1);
    end
    trellis.numInputSymbols  = 2;
    trellis.numOutputSymbols = 2^n;
    trellis.numStates        = 2^m;
    trellis.nextStates = zeros(2^m, 2);
    trellis.outputs    = zeros(2^m, 2);
    for s = 0:2^m-1
        for u = 0:1
            reg = [u, bitget(s, m:-1:1)];
            out = mod(taps * reg.', 2);
            trellis.nextStates(s+1, u+1) = u * 2^(m-1) + floor(s / 2);
            trellis.outputs(s+1, u+1)    = (2.^(n-1:-1:0)) * out;
        end
    end
end
