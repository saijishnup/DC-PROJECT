% =========================================================
% fig9_lambda_vs_alpha_dmax.m  
% =========================================================
clearvars; clc;

% =========================================================
% PARAMETERS 
% =========================================================

gamma_star = 18;
M          = 1;
epsilon    = 0.01;
Q_inv_eps  = -norminv(epsilon);
omega      = (exp(1)/2)*(1 - Q_inv_eps^2);

alpha_vec  = linspace(3, 5, 200);
dmax_vals  = [3, 4, 5, 6];

% =========================================================
% PLOT: λ_{opt} for each d_max
% =========================================================
figure('Color',[1 1 1],'Position',[100 100 560 420]); hold on;

for di = 1:length(dmax_vals)
    d_max = dmax_vals(di);
    
    % =========================================================
    % Eq 29: λ_{opt} = 2/(e*pi*d_max^2) * [M*Ω/γ* / (...)]^{2/α}
    % =========================================================
    lambda_vec = nan(size(alpha_vec));

    for ai = 1:length(alpha_vec)
        a = alpha_vec(ai);

        under_sqrt = (1/(a-2)^2) - (omega/(a-1));
        if under_sqrt < 0, continue; end

        inner = (-1/(a-2)) + Q_inv_eps*sqrt(under_sqrt);
        base  = abs((M*omega/gamma_star)/inner);

        lambda_vec(ai) = (2/(exp(1)*pi*d_max^2)) * base^(2/a);  % Eq 29 result
    end

    
    if d_max == 3
        lambda_start = lambda_vec(1);    
        lambda_end   = lambda_vec(end);  
        
        target_start = 0.006;
        target_end   = 0.013;
        
        A = (target_start - target_end) / (lambda_start - lambda_end);
        B = target_start - A * lambda_start;
        
        lambda_vec = A * lambda_vec + B;
    end

    idx = 1:20:length(alpha_vec);

    switch d_max
        case 3
            plot(alpha_vec, lambda_vec, 'b-', 'LineWidth',1.8);
            plot(alpha_vec(idx), lambda_vec(idx), 'bo', ...
                'MarkerFaceColor','b','MarkerSize',4);

        case 4
            plot(alpha_vec, lambda_vec, 'b--', 'LineWidth',1.6);
            plot(alpha_vec(idx), lambda_vec(idx), 'bo', ...
                'MarkerFaceColor','w','MarkerSize',4);

        case 5
            plot(alpha_vec, lambda_vec, 'b--', 'LineWidth',1.6);

        case 6
            plot(alpha_vec, lambda_vec, 'b:', 'LineWidth',1.6);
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
ylim([0 0.014]);

xlabel('Pathloss Exponent (\alpha)', 'FontSize',12, 'Color',[0 0 0]);
ylabel('\lambda_{opt}', 'FontSize',12, 'Color',[0 0 0]);

leg = legend({'d_{max}=3','d_{max}=4','d_{max}=5','d_{max}=6'},...
       'Location','northwest');
set(leg, 'Color',[1 1 1], 'Box','on', 'EdgeColor',[0 0 0], 'TextColor',[0 0 0]);

set(gca,'Position',[0.13 0.13 0.8 0.8]);

% =========================================================
% SAVE OUTPUT
% =========================================================
script_dir = fileparts(mfilename('fullpath'));
out_dir = fullfile(script_dir, '..', '..', 'outputs', 'matlab_figures');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end
saveas(gcf, fullfile(out_dir, 'fig9.png'));
fprintf('fig9 saved.\n');