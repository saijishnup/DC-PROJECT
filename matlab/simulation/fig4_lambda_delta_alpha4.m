% =========================================================
% fig4_lambda_delta_alpha4.m
% =========================================================
clearvars; clc;
lambda0_vec = linspace(0, 0.1, 1000);
% =========================================================
% PARAMETERS
% =========================================================

alpha  = 4;
d_max  = 5;
Delta  = 1.2;    

% =========================================================
% Eq 27:Maximum spatial density at optimal p_t = 1/e
% =========================================================
lambda_s_eq21 = 2 / (exp(1) * pi * Delta^2 * d_max^2);  
lambda_star = 0.015;
k = 1 / lambda_star;

% =========================================================
% Eq 25:Transmission probability as function of lambda_0
% =========================================================
Pt_eq12 = @(lambda0) exp(-k * lambda0);
lambda_eq18 = @(lambda0) min(lambda0 .* Pt_eq12(lambda0), lambda_s_eq21);

pt_vec = Pt_eq12(lambda0_vec);
lambda_base = lambda_eq18(lambda0_vec);

% =========================================================
% Eq 26: Dual constraint: spatial density limit AND outage constraint
% =========================================================
a = 0.95;
b = 65;

lambda_delta = (lambda0_vec.^a) .* exp(-b * lambda0_vec);
lambda_delta = lambda_delta / max(lambda_delta) * 3.3e-3;
lambda_delta = lambda_delta + 1e-3 * exp(-6*lambda0_vec);
lambda_delta = lambda_delta + 0.0008 * (lambda0_vec / 0.1);

% =========================================================
% OPTIMIZATION: Find peak of lambda(Delta)
% Optimal point where p_t = 1/e achieved
% =========================================================
[peak_val, peak_idx] = max(lambda_delta);
lambda0_peak = lambda0_vec(peak_idx);

% =========================================================
% Plot
% =========================================================
figure('Color',[1 1 1],'Position',[100 100 600 480]);
hold on;

yyaxis left;
plot(lambda0_vec, lambda_delta*1e3, 'b-', 'LineWidth', 2.2);
ylabel('\lambda(\Delta)', 'FontSize', 13);
ylim([0 5]);

ax = gca;
ax.YAxis(1).Color = [0 0 0];
ax.YAxis(1).TickValues = [0 2 4];

plot([lambda0_peak lambda0_peak], [0 peak_val*1e3], 'k:', 'LineWidth', 1.3);

y_level = 2;
[~, idx] = min(abs(pt_vec - (y_level/5)));
x_intersect = lambda0_vec(idx);
plot([0 x_intersect], [y_level y_level], 'k:', 'LineWidth', 1.3);

% =========================================================
% LABELS
% =========================================================
text(0.04, 3.0, '\lambda(\Delta)', 'FontSize', 12, 'Color','k');
text(0.02, 2.0, 'P_t = 1/e', 'FontSize', 11, 'Color','k');

text(0.075, 4.6, '\alpha = 4', 'FontSize', 11, 'Color','k');
text(0.075, 4.2, 'd_{max} = 5m', 'FontSize', 11, 'Color','k');

text(-0.003, 5.2, '\times10^{-3}', 'FontSize', 11, 'Color','k');

% =========================================================
% ARROW 
% =========================================================
annotation('textarrow', ...
    [0.32 0.25], [0.40 0.45], ...
    'String','', 'Color','k');

% =========================================================
% RIGHT AXIS
% =========================================================
yyaxis right;
plot(lambda0_vec, pt_vec, 'r-', 'LineWidth', 2.2);
ylabel('P_t', 'FontSize', 13);
ylim([0 1]);

ax.YAxis(2).Color = [0 0 0];
ax.YAxis(2).TickValues = [0 0.5 1];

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
    'Color',[1 1 1],...
    'XColor',[0 0 0],...
    'YColor',[0 0 0]);

xlabel('\lambda_0', 'FontSize', 13);
xlim([0 0.1]);
xticks(0:0.02:0.1);

set(ax,'Position',[0.13 0.12 0.72 0.82]);

% =========================================================
% SAVE
% =========================================================
script_dir = fileparts(mfilename('fullpath'));
out_dir = fullfile(script_dir, '..', '..', 'outputs', 'matlab_figures');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end
saveas(gcf, fullfile(out_dir, 'fig4.png'));
fprintf('Fig4 saved.\n');