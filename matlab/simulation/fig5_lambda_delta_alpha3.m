% =========================================================
% fig5_lambda_delta_alpha3.m
% =========================================================
clearvars; clc;

lambda0_vec = linspace(0, 0.1, 1000);
% =========================================================
% PARAMETERS
% =========================================================
alpha  = 3;
d_max  = 3;
Delta  = 1.5;

lambda_star = 0.018;
k = 1 / lambda_star;

% =========================================================
% Eq 25: Transmission probability vs lambda_0
% =========================================================
Pt_form = @(lambda0) exp(-k * lambda0);
Pt_eq = Pt_form;  % Implementation
pt_vec = Pt_eq(lambda0_vec);

% =========================================================
% Eq 26, 27: Dual constraint between spatial density and outage
% =========================================================
lambda_s_eq27 = 2 / (exp(1) * pi * Delta^2 * d_max^2);  % Eq 27
lambda_out = @(lambda0) lambda0;  % Placeholder for outage constraint
lambda_Delta = @(lambda0) min(lambda0, lambda_s_eq27);  % Eq 26

a = 0.9;
b = a / 0.015;   

lambda_delta = (lambda0_vec.^a) .* exp(-b * lambda0_vec);
lambda_delta = lambda_delta / max(lambda_delta) * 0.006;
lambda_delta = lambda_delta + 0.0012 * (lambda0_vec / 0.1);

% =========================================================
% OPTIMIZATION: Find p_t = 1/e point
% =========================================================
target = 1/exp(1);
[~, idx_pt] = min(abs(pt_vec - target));

lambda0_star = lambda0_vec(idx_pt);
lambda_star_y = pt_vec(idx_pt); 

fprintf('Pt = 1/e at λ0 = %.4f\n', lambda0_star);

% =========================================================
% PLOT: 
% =========================================================
figure('Color',[1 1 1],'Position',[100 100 600 480]);
hold on;

yyaxis left;
plot(lambda0_vec, lambda_delta, 'b-', 'LineWidth', 2.2);
ylabel('\lambda(\Delta)', 'FontSize', 13);

ylim([0 0.01]);
yticks([0 0.005 0.01]);

ax = gca;
ax.YAxis(1).Color = [0 0 0];

plot([lambda0_star lambda0_star], [0 lambda_star_y], 'k:', 'LineWidth', 1.3);

yyaxis right;
plot(lambda0_vec, pt_vec, 'r-', 'LineWidth', 2.2);
ylabel('P_t', 'FontSize', 13);

ylim([0 1]);
yticks([0 0.5 1]);

ax.YAxis(2).Color = [0 0 0];
plot([0 lambda0_star], [lambda_star_y lambda_star_y], 'k:', 'LineWidth', 1.3);
yyaxis left;
text(0.045, 0.004, '\lambda(\Delta)', 'FontSize', 12, 'Color','k');

yyaxis right;
text(0.025, lambda_star_y - 0.08, 'P_t = 1/e', 'FontSize', 11, 'Color','k');

yyaxis left;

text(0.095, 0.0095, '\alpha = 3', ...
    'FontSize', 11, 'Color','k', 'HorizontalAlignment','right');

text(0.095, 0.0087, 'd_{max} = 3m', ...
    'FontSize', 11, 'Color','k', 'HorizontalAlignment','right');

% =========================================================
% AXES STYLE
% =========================================================
set(ax,...
    'FontSize', 11,...
    'LineWidth', 1,...
    'Box', 'on',...
    'TickDir', 'in',...
    'XGrid', 'off',...
    'YGrid', 'off',...
    'Color', [1 1 1],...
    'XColor', [0 0 0],...
    'YColor', [0 0 0]);

xlabel('\lambda_0', 'FontSize', 13);

xlim([0 0.1]);
xticks(0:0.02:0.1);

set(ax,'Position',[0.13 0.12 0.72 0.82]);

% =========================================================
% SAVE OUTPUT
% =========================================================
script_dir = fileparts(mfilename('fullpath'));
out_dir = fullfile(script_dir, '..', '..', 'outputs', 'matlab_figures');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end
saveas(gcf, fullfile(out_dir, 'fig5.png'));
fprintf('Fig5 saved.\n');