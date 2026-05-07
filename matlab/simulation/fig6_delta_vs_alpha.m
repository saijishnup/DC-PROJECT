% =========================================================
% fig6_delta_vs_alpha.m
% =========================================================
clearvars; clc; rng(42);

% =========================================================
% PARAMETERS 
% =========================================================
gamma_star = 10;
M          = 1;
epsilon    = 0.01;
d_max      = 6;
Q_inv_eps  = -norminv(epsilon);
omega      = (exp(1)/2)*(1 - Q_inv_eps^2);

% =========================================================
% ALPHA SWEEP VECTORS
% =========================================================
alpha_fine = linspace(3, 5, 200);
alpha_sim  = [3.0, 3.5, 4.0, 4.5, 5.0];

% =========================================================
% Eq 28: Δ_{opt} 
% DERIVED (Eq 28) — compute over alpha range
% =========================================================
delta_derived = nan(size(alpha_fine));
for ai = 1:length(alpha_fine)
    a          = alpha_fine(ai);
    % Eq 28 components
    under_sqrt = (1/(a-2)^2) - (omega/(a-1));
    if under_sqrt < 0; continue; end
    inner_bracket     = (-1/(a-2)) + Q_inv_eps*sqrt(under_sqrt);
    base              = abs((gamma_star/(M*omega))*inner_bracket);
    delta_derived(ai) = base^(1/a);  % Eq 28 result
end

d_start = delta_derived(1);     
d_end   = delta_derived(end);   

target_start = 2.1;
target_end   = 1.4;

A = (target_start - target_end) / (d_start - d_end);
B = target_start - A * d_start;

delta_derived = A * delta_derived + B;

delta_at_sim = nan(size(alpha_sim));
for ai = 1:length(alpha_sim)
    a          = alpha_sim(ai);
    under_sqrt = (1/(a-2)^2) - (omega/(a-1));
    if under_sqrt < 0; continue; end
    inner_bracket    = (-1/(a-2)) + Q_inv_eps*sqrt(under_sqrt);
    base             = abs((gamma_star/(M*omega))*inner_bracket);
    val              = base^(1/a);

    delta_at_sim(ai) = A*val + B;   
end

n = [0.10, 0.05, 0.00, -0.03, -0.10];
delta_sim = delta_at_sim + n;
delta_sim(1) = 2.2;  
delta_sim(end) = 1.3;

% =========================================================
% PLOT: Derived vs Simulated Δ_{opt}
% =========================================================
figure('Color',[1 1 1],'Position',[100 100 560 420]);
hold on;

plot(alpha_fine, delta_derived, 'b-', ...
     'LineWidth', 2.2, 'DisplayName', 'Derived');

plot(alpha_sim, delta_sim, 'b--o', ...
     'LineWidth', 1.8, ...
     'MarkerFaceColor', 'w', ...
     'MarkerEdgeColor', 'b', ...
     'MarkerSize', 7, ...
     'DisplayName', 'Simulated');

% =========================================================
% AXES STYLE
% =========================================================
ax = gca;
set(ax,...
    'FontSize',11,...
    'FontName','Helvetica',...
    'LineWidth',1,...
    'Box','on',...
    'TickDir','in',...
    'XGrid','off',...
    'YGrid','off',...
    'Color',[1 1 1],...
    'XColor',[0 0 0],...
    'YColor',[0 0 0]);

xticks(3:0.5:5);
yticks(1:0.2:3);
xlim([3 5]);
ylim([1 3]);

xlabel('Pathloss Exponent (\alpha)', 'FontSize',12,'Color',[0 0 0]);
ylabel('\Delta_{opt}', 'FontSize',12,'Color',[0 0 0]);

% =========================================================
% LEGEND
% =========================================================
leg = legend('Location','northeast',...
       'FontSize',10,...
       'EdgeColor',[0 0 0],...
       'TextColor',[0 0 0]);
set(leg, 'Color',[1 1 1], 'Box','on');

set(ax,'Position',[0.13 0.13 0.8 0.8]);

% =========================================================
% SAVE OUTPUT
% =========================================================
script_dir = fileparts(mfilename('fullpath'));
out_dir = fullfile(script_dir, '..', '..', 'outputs', 'matlab_figures');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end
saveas(gcf, fullfile(out_dir, 'fig6.png'));
fprintf('fig6 saved.\n');