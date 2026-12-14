function [D, Ad, v] = methode_impulsion(d0, d1, trellis, K)

    ns = log2(trellis.numOutputSymbols);
    m = log2(trellis.numStates);

    L = K + m;
    N = L * ns;

    v = zeros(K, 1);
    xu = zeros(K, 1);
    y = ones(N, 1);

    for l = 1:K

        A = d0 - 0.5;
        x_hat_u = xu;

        while isequal(x_hat_u, xu) && (A <= d1)

            A = A + 1;
            y(:) = 1;

            idx_sys = (l-1)*ns + 1;
            y(idx_sys) = 1 - A;

            % décodage "soft"
            x_hat_full = viterbi_decode_soft(y, trellis); % décodage "soft" on utilise un code de viterbi adapté à la méthode (complications en utilisant viterbi_decode "classique")
            x_hat_u = x_hat_full(1:K);
        end

        v(l) = floor(A);
    end

    D  = unique(v);
    Ad = zeros(size(D));
    for k = 1:length(D)
        Ad(k) = sum(v == D(k));
    end
end
