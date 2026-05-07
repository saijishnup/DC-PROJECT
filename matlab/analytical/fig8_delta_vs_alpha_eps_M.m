% =========================================================
% fig8_delta_vs_alpha_eps_M.m
% =========================================================
clearvars; clc;

% =========================================================
% PARAMETERS 
% =========================================================

alpha_vec = linspace(3, 5, 200);
M_vals    = [1, 4, 16, 64];
eps_vals      = [0.1,  0.01];
gamma_vals    = [15,   50  ];
linestyles    = {'--', '-' };

colors = {[0 0 0.8], [0.8 0 0], [0 0.6 0], [0 0.8 0.8]};

figure('Color',[1 1 1],'Position',[100 100 700 500]);
hold on;
legend_entries = cell(length(eps_vals) * length(M_vals), 1);
entry_idx = 0;

for ei = 1:length(eps_vals)
    epsilon    = eps_vals(ei);

    gamma_star = gamma_vals(ei);
    Q_inv_eps  = -norminv(epsilon);
    omega      = (exp(1)/2)*(1 - Q_inv_eps^2);  % Omega for this epsilon
    ls         = linestyles{ei};

    % =========================================================
    % Eq 28: Δ_{opt} for given ε and γ* parameters
    % Eq 28 form: Delta_opt = (gamma_star/(M*Omega) * (-1/(α-2) + Q_inv_eps*sqrt(...)))^(1/α)
    % =========================================================

    for mi = 1:length(M_vals)
        M         = M_vals(mi);
        delta_vec = nan(size(alpha_vec));

        for ai = 1:length(alpha_vec)
            a          = alpha_vec(ai);
            % Eq 28 computation for this alpha and M
            under_sqrt = (1/(a-2)^2) - (omega/(a-1));
            if under_sqrt < 0; continue; end
            inner_bracket = (-1/(a-2)) + Q_inv_eps*sqrt(under_sqrt);
            base          = abs((gamma_star/(M*omega))*inner_bracket);
            delta_vec(ai) = base^(1/a);  % Eq 28 result
        end

        plot(alpha_vec, delta_vec, ...
             'Color',     colors{mi}, ...
             'LineStyle', ls, ...
             'LineWidth', 1.8);

        entry_idx = entry_idx + 1;
        legend_entries{entry_idx} = sprintf('M=%d (\\epsilon=%.2f)', M, epsilon);
    end
end

% =========================================================
% AXES STYLE
% =========================================================
set(gca, ...
    'Color',     [1 1 1], ...
    'XColor',    [0 0 0], ...
    'YColor',    [0 0 0], ...
    'GridColor', [0.8 0.8 0.8], ...
    'FontSize',  12, ...
    'LineWidth', 1.0, ...
    'Box',       'on', ...
    'XGrid',     'on', ...
    'YGrid',     'on');

xlabel('Pathloss Exponent (\alpha)', 'FontSize', 13, 'Color', [0 0 0]);
ylabel('\Delta_{opt}',               'FontSize', 13, 'Color', [0 0 0]);
xlim([3 5]);
ylim([0.5 3.5]);

% =========================================================
% LEGEND
% =========================================================
legend(legend_entries, ...
       'Location',  'northeast', ...
       'FontSize',   8, ...
    'TextColor', [0 0 0], ...
       'Color',     [1 1 1], ...
       'EdgeColor', [0 0 0]);

% =========================================================
% SAVE OUTPUT
% =========================================================
script_dir = fileparts(mfilename('fullpath'));
out_dir = fullfile(script_dir, '..', '..', 'outputs', 'matlab_figures');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end
saveas(gcf, fullfile(out_dir, 'fig8.png'));
fprintf('fig8 saved.\n');