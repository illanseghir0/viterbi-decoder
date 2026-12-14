clear;
clc;

S23     = load('results/code_23.mat');
S57     = load('results/code_75.mat');
S1315   = load('results/code_1315.mat');
S133171 = load('results/code_133171.mat');

% Même grille de Eb/N0
EbN0dB = S57.EbN0dB;

% >>> Longueur de trame (à adapter au bon champ dans tes .mat) <<<
if isfield(S57, 'K')
    Ntrame = S57.K;              % ex : nombre de bits d'information par trame
elseif isfield(S57, 'Nb_bits')
    Ntrame = S57.Nb_bits;
else
    error('Impossible de trouver la longueur de trame dans S57 (champ K, Nb_bits, etc.).');
end

% >>> TEP théorique pour la BPSK non codée <<<
Pb_th    = S57.Pb_u;             % TEB théorique BPSK non codée
TEP_th   = 1 - (1 - Pb_th).^Ntrame;

% Tracer TEP simulés
figure;
semilogy(EbN0dB, S23.TEP,     '-s', 'LineWidth', 1.2); hold on;
semilogy(EbN0dB, S57.TEP,     '-o', 'LineWidth', 1.2);
semilogy(EbN0dB, S1315.TEP,   '-^', 'LineWidth', 1.2);
semilogy(EbN0dB, S133171.TEP, '-d', 'LineWidth', 1.2);

% Courbe BPSK non codée (TEP théorique)
semilogy(EbN0dB, TEP_th, '--', 'LineWidth', 1.2);

leg = { '(2,3)_8', ...
        '(5,7)_8', ...
        '(13,15)_8', ...
        '(133,171)_8', ...
        'BPSK non codée (TEP théorique)' };

grid on;
xlabel('E_b/N_0 (dB)');
ylabel('TEP');
title('Impact de la mémoire du code convolutif sur le TEP (treillis fermé)');
legend(leg, 'Location', 'southwest');
ylim([1e-6 1]);   % à ajuster si besoin
