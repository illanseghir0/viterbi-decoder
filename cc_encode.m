function c = cc_encode(u, trellis)

    u = u(:);
    K = length(u);

    m = log2(trellis.numStates); % nb de mémoires

    % fermeture treillis
    u_ext = [u; zeros(m,1)];
    L = length(u_ext);

    n_out = log2(trellis.numOutputSymbols); % nb de bits de sortie

    c = zeros(L * n_out, 1);
    state = 0;

    idx = 1;
    for k = 1:L
        in_bit = u_ext(k);  % bit d'entrée

        out_dec = trellis.outputs(state+1, in_bit+1); % sortie associée

        out_bits = bitget(out_dec, n_out:-1:1).';

        % Ecriture dans le mot de code
        c(idx:idx+n_out-1) = out_bits; 
        idx = idx + n_out;

        state = trellis.nextStates(state+1, in_bit+1);
    end
end
