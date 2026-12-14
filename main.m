clear
clc

%% Parametres
% -------------------------------------------------------------------------
% Main original
% K = 1024; % Nombre de bits de message

% N = 1024;

% R = K/N; % Rendement de la communication

M = 2;   % Modulation BPSK <=> 2 symboles

% Paramètres code convolutif
trellis = conv_trellis(3, [5 7]);  % treillis (same as poly2trellis, without the Communications Toolbox)
decision = 'hard';                 % 'hard' or 'soft' decision Viterbi decoding
m = log2(trellis.numStates);   % Memoire du code
n_out = log2(trellis.numOutputSymbols); % Nbr de sorties du code
nb_etats = trellis.numStates;


% RAJOUT (redéfinition paramètres)
K = 1024; % Nombre de bits de message
L = K + m; % bits d'entrée (avec fermeture du treillis)
N = n_out * L; % bits codés transmis
R = K / N; % Rendement de la communication (0.5)
% RAJOUT


EbN0dB_min  = 0; % Minimum de EbN0
EbN0dB_max  = 10; % Maximum de EbN0
EbN0dB_step = 1;% Pas de EbN0

nbrErreur  = 100;  % Nombre d'erreurs à observer avant de calculer un BER
nbrBitMax = 100000;% Nombre de bits max à simuler
TEBMin     = 1e-9; % BER min

EbN0dB  = EbN0dB_min:EbN0dB_step:EbN0dB_max;     % Points de EbN0 en dB à simuler
EbN0    = 10.^(EbN0dB/10);% Points de EbN0 à simuler
EsN0    = R*log2(M)*EbN0; % Points de EsN0
sigmaz2 = 1./(2 * EsN0);  % Variance de bruit pour chaque EbN0

%% Méthode de l'impulsion : spectre et TEP théorique
d0 = 1;
d1 = 100;

[D_imp, Ad_imp, ~] = methode_impulsion(d0, d1, trellis, K);
d_min = min(D_imp); % distance libre du code, donnée par la méthode de l'impulsion

TEP_imp = zeros(size(EbN0));
for iSNR = 1:length(EbN0)
    TEP_imp(iSNR) = 0.5 * sum( Ad_imp .* erfc( sqrt( D_imp * R * EbN0(iSNR) ) ) );
end


%% Initialisation des vecteurs de résultats
TEP = zeros(1,length(EbN0dB));
TEB = zeros(1,length(EbN0dB));

Pb_u = 0.5*erfc(sqrt(EbN0)); % Probabilité d'erreur non codée (= qfunc(sqrt(2*EbN0)))
Pe_u = 1-(1-Pb_u).^K;

%% Préparation de l'affichage
figure(1)
semilogy(EbN0dB,Pb_u,'--', 'LineWidth',1.5,'DisplayName','Pb (BPSK théorique)');
hold all
semilogy(EbN0dB,Pe_u,'--', 'LineWidth',1.5,'DisplayName','Pe (BPSK théorique)');
semilogy(EbN0dB,TEP_imp,'-.', 'LineWidth',1.5, 'DisplayName','TEP (méthode de l''impulsion)');
hTEB = semilogy(EbN0dB,TEB,'LineWidth',1.5,'XDataSource','EbN0dB', 'YDataSource','TEB', 'DisplayName','TEB Monte Carlo');
hTEP = semilogy(EbN0dB,TEP,'LineWidth',1.5,'XDataSource','EbN0dB', 'YDataSource','TEP', 'DisplayName','TEP Monte Carlo');
ylim([1e-6 1])
grid on
xlabel('$\frac{E_b}{N_0}$ en dB','Interpreter', 'latex', 'FontSize',14)
ylabel('TEB / TEP','Interpreter', 'latex', 'FontSize',14)
legend()

%% Préparation de l'affichage en console

line       =  '|------------|---------------|------------|------------|----------|----------|------------------|-------------------|--------------|\n';
msg_header =  '|  Eb/N0 dB  |    Bit nbr    |  Bit err   |  Pqt err   |   TEB    |   TEP    |     Debit Tx     |      Debit Rx     | Tps restant  |\n';
msgFormat  =  '|   %7.2f  |   %9d   |  %9d |  %9d | %2.2e | %2.2e |  %10.2f MO/s |   %10.2f MO/s |   %8.2f s |\n';
fprintf(line      );
fprintf(msg_header);
fprintf(line      );


%% Simulation
for iSNR = 1:length(EbN0dB)
    reverseStr = ''; % Pour affichage en console stat_erreur
    
    pqtNbr  = 0; % Nombre de paquets envoyés
    bitErr  = 0; % Nombre de bits faux
    pqtErr  = 0; % Nombre de paquets faux
    T_rx = 0;
    T_tx = 0;
    general_tic = tic;
    while (bitErr < nbrErreur && pqtNbr*K < nbrBitMax)
        pqtNbr = pqtNbr + 1;
        
        %% Emetteur
        tx_tic  = tic;                 % Mesure du débit d'encodage
        u       = randi([0,1],K,1);    % Génération du message aléatoire
        c       = cc_encode(u, trellis);                  % Encodage
        x       = 1-2*c;               % Modulation BPSK
        T_tx    = T_tx+toc(tx_tic);    % Mesure du débit d'encodage
        debitTX = pqtNbr*K/8/T_tx/1e6;
        
        %% Canal
        z = sqrt(sigmaz2(iSNR)) * randn(size(x)); % Génération du bruit blanc gaussien
        y = x + z;                          % Ajout du bruit blanc gaussien

        %% Recepteur
        rx_tic = tic;                  % Mesure du débit de décodage
        if strcmp(decision, 'soft')
            u_rec = viterbi_decode_soft(y, trellis);
        else
            u_rec = viterbi_decode(double(y < 0), trellis);
        end

        
        BE      = sum(u(:) ~= u_rec(:)); % Nombre de bits faux sur cette trame
        bitErr  = bitErr + BE;
        pqtErr  = pqtErr + double(BE>0);
        T_rx    = T_rx + toc(rx_tic);  % Mesure du débit de décodage
        debitRX = pqtNbr*K/8/T_rx/1e6;
        %% Affichage du résultat
        if mod(pqtNbr,100) == 1
            pct1 = bitErr/nbrErreur;
            pct2 = pqtNbr*K/nbrBitMax;
            pct  = max(pct1, pct2);
            
            display_str = sprintf(msgFormat,...
                EbN0dB(iSNR),               ... % EbN0 en dB
                pqtNbr*K,                   ... % Nombre de bits envoyés
                bitErr,                     ... % Nombre d'erreurs observées
                pqtErr,                     ... % Nombre d'erreurs observées
                bitErr/(pqtNbr*K),          ... % TEB
                pqtErr/pqtNbr,              ... % TEP
                debitTX,                    ... % Débit d'encodage
                debitRX,                    ... % Débit de décodage
                toc(general_tic)/pct*(1-pct)); % Temps restant
            lr = length(reverseStr);
            msg_sz =  fprintf([reverseStr, display_str]);
            reverseStr = repmat(sprintf('\b'), 1, msg_sz-lr);
            
            TEB(iSNR) = bitErr/(pqtNbr*K);
            TEP(iSNR) = pqtErr/pqtNbr;
            refreshdata(hTEB);
            refreshdata(hTEP);
        end
        
    end
    
    display_str = sprintf(msgFormat, EbN0dB(iSNR), pqtNbr*K, bitErr, pqtErr, bitErr/(pqtNbr*K), pqtErr/pqtNbr, debitTX, debitRX, 0);
    fprintf(reverseStr);
    msg_sz =  fprintf(display_str);
    reverseStr = repmat(sprintf('\b'), 1, msg_sz);
    
    TEB(iSNR) = bitErr/(pqtNbr*K);
    TEP(iSNR) = pqtErr/pqtNbr;
    refreshdata(hTEB);
    refreshdata(hTEP);
    drawnow limitrate
    
    if TEB(iSNR) < TEBMin
        break
    end
    
end

debitTX_final = debitTX;
debitRX_final = debitRX;

fprintf(line      );
% modif pour save un fichier .mat pour le treillis simulé
if strcmp(decision, 'soft'), out_file = 'results/code_75_soft.mat'; else, out_file = 'results/code_75.mat'; end
save(out_file, ...
    'EbN0dB','TEB','TEP', ...        % courbes Monte Carlo
    'R','K','N', ...                 % paramètres de transmission
    'Pb_u','Pe_u', ...               % courbes théoriques non codées
    'm','nb_etats','d_min', ...      % caractéristiques du code
    'debitTX_final','debitRX_final') % débits finaux







