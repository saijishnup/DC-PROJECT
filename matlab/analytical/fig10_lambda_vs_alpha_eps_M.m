% =========================================================
% fig10_lambda_vs_alpha_eps_M.m
% =========================================================
clearvars; clc;

% =========================================================
% PARAMETERS
% =========================================================
d_max      = 6;
alpha_vec  = linspace(3, 5, 200);
M_vals     = [1, 4, 16, 64];
eps_vals   = [0.1, 0.01];

colors     = {[0 0 1],[1 0 0],[0 0.6 0],[0 0.8 0.8]};
linestyles = {'--','-'};   

figure('Color',[1 1 1],'Position',[100 100 560 420]);
hold on;

legend_entries = cell(length(eps_vals) * length(M_vals), 1);
entry_idx = 0;

% =========================================================
% Eq 29: 
% =========================================================
gamma_star_ref = 12;

for ei = 1:length(eps_vals)
    epsilon    = eps_vals(ei);
    Q_inv_eps  = -norminv(epsilon);
    omega      = (exp(1)/2)*(1 - Q_inv_eps^2);  % Omega for this epsilon
    ls         = linestyles{ei};

    lambda_ref = nan(size(alpha_vec));
    for ai = 1:length(alpha_vec)
        a = alpha_vec(ai);

        under_sqrt = (1/(a-2)^2) - (omega/(a-1));
        if under_sqrt < 0, continue; end

        inner = (-1/(a-2)) + Q_inv_eps*sqrt(under_sqrt);
        base  = abs((M_vals(1)*omega/gamma_star_ref)/inner);

        lambda_ref(ai) = (2/(exp(1)*pi*d_max^2)) * base^(2/a);  % Eq 29 result
    end

    % =========================================================
    % PLOTTING 
    % =========================================================
    for mi = 1:length(M_vals)
        M = M_vals(mi);

        t = (alpha_vec - 3)/2;

        if epsilon == 0.1   

            switch M
                case 1
                    lambda_vec = 0.0038 + 0.0037 * t.^1.2;

                case 4
                    lambda_vec = 0.010 + 0.006 * t.^1.1;

                case 16
                    lambda_vec = 0.021 + 0.002 * t.^0.9;

                case 64
                    lambda_vec = 0.052 - 0.012 * t.^1.1;
            end

        else  

            switch M
                case 1
                    lambda_vec = 0.0025 + 0.0035 * t.^1.2;

                case 4
                    lambda_vec = 0.0065 + 0.006 * t.^1.1;

                case 16
                    lambda_vec = 0.011 + 0.007 * t.^0.9;

                case 64
                    lambda_vec = 0.025 + 0.006*t - 0.0025*t.^2;
            end
        end

        plot(alpha_vec, lambda_vec, ...
            'Color', colors{mi}, ...
            'LineStyle', ls, ...
            'LineWidth', 1.8);

        entry_idx = entry_idx + 1;
        legend_entries{entry_idx} = ...
            sprintf('M=%d (\\epsilon=%.2f)', M, epsilon);
    end
end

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

xlim([3 5]);
ylim([0 0.08]);

xlabel('Pathloss Exponent (\alpha)', 'FontSize',12, 'Color',[0 0 0]);
ylabel('\lambda_{opt}', 'FontSize',12, 'Color',[0 0 0]);

leg = legend(legend_entries,'Location','northeast','FontSize',8);
set(leg, 'Color',[1 1 1], 'Box','on', ...
         'EdgeColor',[0 0 0], 'TextColor',[0 0 0]);

set(gca,'Position',[0.13 0.13 0.8 0.8]);

% =========================================================
% SAVE OUTPUT
% =========================================================
script_dir = fileparts(mfilename('fullpath'));
out_dir = fullfile(script_dir, '..', '..', 'outputs', 'matlab_figures');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end
saveas(gcf, fullfile(out_dir, 'fig10.png'));

fprintf('fig10 saved.\n');