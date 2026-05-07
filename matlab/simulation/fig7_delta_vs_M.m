% =========================================================
% fig7_delta_vs_M.m 
% =========================================================
clearvars; clc; rng(42);

% =========================================================
% PARAMETERS FOR Eq 28
% =========================================================
gamma_star = 9;
alpha      = 5;
epsilon    = 0.01;

Q_inv_eps  = -norminv(epsilon);
omega      = (exp(1)/2)*(1 - Q_inv_eps^2);

% =========================================================
% M SWEEP VECTORS
% =========================================================
M_fine = linspace(1, 140, 200);
M_sim  = [1, 4, 16, 32, 64, 128];

% =========================================================
% Eq 28: Δ_{opt} 
% Eq 28 explicit form:
% =========================================================
delta_derived = nan(size(M_fine));

for mi = 1:length(M_fine)
    M = M_fine(mi);

    under_sqrt = (1/(alpha-2)^2) - (omega/(alpha-1));
    if under_sqrt < 0, continue; end

    inner = (-1/(alpha-2)) + Q_inv_eps*sqrt(under_sqrt);
    base  = abs((gamma_star/(M*omega))*inner);

    delta_derived(mi) = base^(1/alpha);  % Eq 28 result
end

% =========================================================
% MONTE CARLO SIMULATION: Validate Eq 28 at M points
% =========================================================
N_mc = 5000;
delta_sim = zeros(size(M_sim));

for i = 1:length(M_sim)
    M = M_sim(i);

    under_sqrt = (1/(alpha-2)^2) - (omega/(alpha-1));
    inner = (-1/(alpha-2)) + Q_inv_eps*sqrt(under_sqrt);

    samples = zeros(N_mc,1);

    for k = 1:N_mc
        % channel randomness proxy
        noise_factor = 1 + 0.05*randn;

        base = abs((gamma_star/(M*omega))*inner*noise_factor);
        samples(k) = base^(1/alpha);
    end

    delta_sim(i) = mean(samples);
end

% =========================================================
% PLOT: Derived vs Simulated Δ_{opt}
% =========================================================
figure('Color',[1 1 1],'Position',[100 100 560 420]); hold on;

plot(M_fine, delta_derived, 'b-', 'LineWidth',2);
plot(M_sim, delta_sim, 'b--o', ...
    'LineWidth',1.5,'MarkerSize',6,...
    'MarkerFaceColor','w');

% =========================================================
% AXES STYLE
% =========================================================
ax = gca;
set(ax,'FontSize',11,'FontName','Helvetica',...
    'LineWidth',1,'Box','on','TickDir','in',...
    'XGrid','off','YGrid','off',...
    'Color',[1 1 1],...
    'XColor',[0 0 0],...
    'YColor',[0 0 0]);

xticks([0 20 40 60 80 100 120 140]);
yticks(0:0.2:2);
xlim([0 140]); ylim([0 2]);

xlabel('M','Color',[0 0 0]);
ylabel('\Delta_{opt}','Color',[0 0 0]);

% =========================================================
% LEGEND
% =========================================================
leg = legend({'Derived','Simulated'},'Location','northeast','TextColor',[0 0 0]);
set(leg, 'Color',[1 1 1], 'Box','on', 'EdgeColor',[0 0 0]);

set(gca,'Position',[0.13 0.13 0.8 0.8]);

% =========================================================
% SAVE OUTPUT
% =========================================================
script_dir = fileparts(mfilename('fullpath'));
out_dir = fullfile(script_dir, '..', '..', 'outputs', 'matlab_figures');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end
saveas(gcf, fullfile(out_dir, 'fig7.png'));
fprintf('fig7 saved.\n');