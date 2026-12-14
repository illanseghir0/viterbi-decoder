function u_hat = viterbi_decode_soft(y, trellis)

    y = y(:);
    ns = log2(trellis.numOutputSymbols);  % nb bits de sortie
    numStates = trellis.numStates;
    m = log2(numStates);                  % mémoire

    N = length(y);
    L = N / ns;                           % nb de sections du treillis
    if abs(L - round(L)) > 1e-9
        error('viterbi_decode_soft : N n''est pas un multiple de ns.');
    end
    L = round(L);
    K = L - m;                            % nb de bits d'info

    % Matrice des métriques de chemin
    J = inf(numStates, L+1);
    J(1,1) = 0;

    % Traceback
    prevState = zeros(numStates, L);
    prevInput = zeros(numStates, L);

    for i = 1:L
        y_seg = y((i-1)*ns + 1 : i*ns).';   % bloc reçu (réel)

        for s = 0:numStates-1
            pm_prev = J(s+1, i);
            if isinf(pm_prev)
                continue;
            end

            for u_in = 0:1
                s_next   = trellis.nextStates(s+1, u_in+1);
                out_dec  = trellis.outputs(s+1, u_in+1);
                out_bits = bitget(out_dec, ns:-1:1);  % bits codés 0/1

                % Mapping BPSK : 0 -> +1, 1 -> -1
                x = 1 - 2*out_bits;

                % Métrique euclidienne
                branchMetric = sum((y_seg - x).^2);

                newMetric = pm_prev + branchMetric;

                if newMetric < J(s_next+1, i+1)
                    J(s_next+1, i+1)      = newMetric;
                    prevState(s_next+1,i) = s;
                    prevInput(s_next+1,i) = u_in;
                end
            end
        end
    end

    % On force l'état final à 0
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
