% Hard vs soft decision Viterbi decoding of the (5,7)_8 code.
% Run main.m with decision = 'hard' and then 'soft' first: each run saves its results in results/.
H = load('results/code_75.mat');
S = load('results/code_75_soft.mat');

figure;
semilogy(H.EbN0dB, H.Pb_u, '--', 'LineWidth', 1.2); hold on;
semilogy(H.EbN0dB, H.TEB, '-o', 'LineWidth', 1.2);
semilogy(S.EbN0dB, S.TEB, '-s', 'LineWidth', 1.2);
grid on;
ylim([1e-6 1]);
xlabel('E_b/N_0 (dB)');
ylabel('TEB');
title('Code (5,7)_8 : décodage de Viterbi à décision dure et souple');
legend('BPSK non codée (théorique)', 'Viterbi, décision dure', 'Viterbi, décision souple', 'Location', 'southwest');
