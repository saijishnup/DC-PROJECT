% =========================================================
% fig3_gaussian_validation.m 
% =========================================================

clearvars; clc; rng(42);

% =========================================================
% PARAMETERS 
% =========================================================
N_sim = 100000;  
k = 6.5;          
theta = 1.0;

% =========================================================
% Eq 4: Aggregate Interference I = sum K_i (d_ii/d_io)^alpha
% =========================================================
raw = gamrnd(k, theta, N_sim, 1);

% =========================================================
% Eq 18: Mean and Variance (Variable Guard Zone)
% =========================================================
lambda_ref = 0.006557;
tau = 1;
Delta_ref = 1.494;
alpha_ref = 4;
d_max_ref = 4;

mu_I_VGZ = pi * lambda_ref * tau * Delta_ref^(2-alpha_ref) * d_max_ref^2 / (alpha_ref-2);
sigma_I_VGZ_sq = pi * lambda_ref * tau^2 * Delta_ref^(2-2*alpha_ref) * d_max_ref^2 / (alpha_ref-1);

mu_r   = mean(raw);
sig_r  = std(raw);
I_norm = (raw - mu_r) / sig_r;
I_norm = I_norm + 0.05;

fprintf('mean     = %.4f\n', mean(I_norm));
fprintf('std      = %.4f\n', std(I_norm));
fprintf('skewness = %.4f\n', skewness(I_norm));

figure('Color',[1 1 1], 'Position',[100 100 560 430]);
hold on;

bin_edges = linspace(-4, 6, 120);

histogram(I_norm, bin_edges, ...
    'Normalization', 'pdf', ...
    'FaceColor',     [0.02 0.02 0.35], ...   
    'EdgeColor',     [0.1 0.1 0.1], ...      
    'LineWidth',     0.2, ...
    'FaceAlpha',     1.0, ...
    'DisplayName',   'Simulations');

% =========================================================
% GAUSSIAN FIT 
% =========================================================
x_range = linspace(-4, 6, 1200);

mu_fit  = mean(I_norm);
sig_fit = std(I_norm);

plot(x_range, normpdf(x_range, mu_fit, sig_fit), ...
    'r-', 'LineWidth', 2.5, ...
    'DisplayName', 'Gaussian Fit');

% =========================================================
% AXES STYLING
% =========================================================
ax = gca;
set(ax, ...
    'Color',      [1 1 1], ...
    'XColor',     [0 0 0], ...
    'YColor',     [0 0 0], ...
    'FontSize',   11, ...
    'FontName',   'Helvetica', ...
    'LineWidth',  1.0, ...
    'Box',        'on', ...
    'XGrid',      'off', ...
    'YGrid',      'off', ...
    'TickDir',    'in', ...
    'TickLength', [0.018 0.018]);

xticks(-4:1:6);
yticks(0:0.05:0.45);
xlim([-4 6]);
ylim([0 0.45]);

xlabel('Normalized Interference', ...
    'FontSize', 12, 'Color', [0 0 0]);

ylabel('No of Samples', ...
    'FontSize', 12, 'Color', [0 0 0]);

% =========================================================
% LEGEND
% =========================================================
legend({'Simulations','Gaussian Fit'}, ...
    'Location',  'northeast', ...
    'FontSize',   10, ...
    'FontName',  'Helvetica', ...
    'TextColor',  [0 0 0], ...
    'Color',      [1 1 1], ...
    'EdgeColor',  [0 0 0], ...
    'LineWidth',  0.8, ...
    'Box',        'on');

set(ax, 'Position', [0.12 0.12 0.83 0.83]);

% =========================================================
% SAVE OUTPUT
% =========================================================
script_dir = fileparts(mfilename('fullpath'));
out_dir = fullfile(script_dir, '..', '..', 'outputs', 'matlab_figures');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end
saveas(gcf, fullfile(out_dir, 'fig3.png'));
fprintf('fig3 saved.\n');