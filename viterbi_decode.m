function u_hat = viterbi_decode(r, trellis)

    r = r(:);
    ns = log2(trellis.numOutputSymbols); % nb de bits de sortie
    numStates = trellis.numStates;
    m = log2(numStates); % mémoire

    N = length(r);
    L = N / ns; % nb de sections du treillis (entrées = K+m)
    K = L - m; % nb de bits d'info

    % Matrice de métriques de chemin
    J = inf(numStates, L+1);
    J(1,1) = 0;

    % Matrices traceback
    prevState = zeros(numStates, L);
    prevInput = zeros(numStates, L);

    for i = 1:L
        r_seg = r((i-1)*ns + 1 : i*ns).';   % bloc reçu de ns bits

        for s = 0:numStates-1
            pm_prev = J(s+1, i);
            if isinf(pm_prev)
                continue;
            end

            for u_in = 0:1
                s_next   = trellis.nextStates(s+1, u_in+1);
                out_dec  = trellis.outputs(s+1, u_in+1);
                out_bits = bitget(out_dec, ns:-1:1);  % bits attendus

                branchMetric = sum(out_bits ~= r_seg); % distance de Hamming sur les bits codés

                newMetric = pm_prev + branchMetric;

                if newMetric < J(s_next+1, i+1)
                    J(s_next+1, i+1)   = newMetric;
                    prevState(s_next+1, i) = s;
                    prevInput(s_next+1, i) = u_in;
                end
            end
        end
    end

    % Traceback
    s_hat = 0;
    u_hat = zeros(K,1);

    for i = L:-1:1
        u_ell  = prevInput(s_hat+1, i);
        s_prev = prevState(s_hat+1, i);

        if i <= K
            u_hat(i) = u_ell;
        end

        s_hat = s_prev;
    end
end
