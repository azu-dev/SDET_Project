function cfg = default_config()
% DEFAULT_CONFIG Return default simulation and optimization parameters.

    % Signal parameters
    cfg.A       = 1.0;          % Nominal symbol amplitude
    % Noise model. alpha_c = 0 selects LAPLACIAN noise (independent I/Q, scale
    % gamma_c, density exp(-|x|/gamma_c)/(2*gamma_c)). Any 0 < alpha_c <= 2
    % selects S-alpha-S noise with that characteristic exponent instead.
    cfg.alpha_c = 0;
    cfg.eta     = 0.90;         % Target attack success probability (ASR >= eta)

    % Experiment 1: Sweep N at fixed nominal SNR
    cfg.exp1.snr_nom_db = 5.0;
    cfg.exp1.N_list     = [16, 32, 64, 128, 256, 512];

    % Experiment 2: Sweep nominal SNR at fixed N
    cfg.exp2.N          = 64;
    cfg.exp2.snr_list   = [-5, 0, 5, 10, 15, 20];

    % Monte Carlo sample counts
    cfg.mc_baseline     = 1500; % Trials for no-attack baseline validation
    cfg.mc_opt          = 300;  % Trials inside optimization (Common Random Numbers)
    cfg.mc_eval         = 1500; % Independent trials for final ASR verification

    % SPRT parameters (error probabilities alpha_err, beta_err)
    cfg.sprt.alpha_err  = 0.01;
    cfg.sprt.beta_err   = 0.01;

    % GLRT nuisance parameter search grid (A, phi)
    cfg.glrt.A_grid     = linspace(0.7, 1.3, 5);
    cfg.glrt.n_phi      = 12;   % Number of phase grid points

    % ALRT nuisance parameter quadrature grid & priors
    cfg.alrt.A_grid     = [0.8, 1.0, 1.2];
    cfg.alrt.A_weights  = [0.25, 0.50, 0.25]; % Truncated prior around A=1
    cfg.alrt.n_phi      = 12;   % Uniform prior over phase

    % Output paths
    projRoot = fileparts(fileparts(fileparts(mfilename('fullpath'))));
    cfg.results_dir = fullfile(projRoot, 'results');
    cfg.figures_dir = fullfile(projRoot, 'results', 'figures');
    if ~exist(cfg.results_dir, 'dir'), mkdir(cfg.results_dir); end
    if ~exist(cfg.figures_dir, 'dir'), mkdir(cfg.figures_dir); end
end
