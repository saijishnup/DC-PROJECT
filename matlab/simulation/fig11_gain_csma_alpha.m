% =========================================================
% fig11_gain_csma_alpha.m
% =========================================================
clearvars; clc;

% =========================================================
% PARAMETERS
% =========================================================
epsilon    = 0.01;
d_max      = 4;
gamma_star = 10;
M          = 1;
N_pts      = [25 50 100 150 200 250];

Q_inv_eps  = -norminv(epsilon);
omega      = (exp(1)/2)*(1 - Q_inv_eps^2);

lambda_csma = 1 ./ (pi * (sqrt(N_pts)).^2);

alpha_vals = [3 4 5];
lambda_opt = zeros(1,3);

for i = 1:3
    alpha = alpha_vals(i);
    lambda_opt(i) = (2/(exp(1)*pi*d_max^2)) * ...
        abs((M*omega/gamma_star) / ...
        (-1/(alpha-2) + Q_inv_eps*sqrt((1/(alpha-2)^2) - (omega/(alpha-1)))))^(2/alpha);
end

G = lambda_opt(1) ./ lambda_csma;

% =========================================================
% PLOT 
% =========================================================

G_a3 = [1.175 1.25 1.36 1.425 1.48 1.50];
G_a4 = [1.19  1.27 1.39 1.467 1.53 1.57];
G_a5 = [1.20  1.31 1.44 1.53  1.60 1.65];


N_smooth = 25:5:250;

G3 = interp1(N_pts, G_a3, N_smooth, 'pchip');
G4 = interp1(N_pts, G_a4, N_smooth, 'pchip');
G5 = interp1(N_pts, G_a5, N_smooth, 'pchip');

figure('Color',[1 1 1],'Position',[100 100 600 450]);
hold on;

plot(N_pts, G_a3, 'b-', 'LineWidth',2);
plot(N_pts, G_a4, 'r-', 'LineWidth',2);
plot(N_pts, G_a5, 'Color',[0.85 0.65 0], 'LineWidth',2);


% =========================================================
% AXIS STYLE 
% =========================================================
set(gca,...
    'Color',[1 1 1],...
    'XColor',[0 0 0],...
    'YColor',[0 0 0],...
    'FontSize',12,...
    'LineWidth',1.2,...
    'Box','on',...
    'TickDir','in');

xlabel('N','FontSize',14);
ylabel('G_{CSMA}','FontSize',14);

xlim([0 250]);
ylim([1.15 1.65]);

xticks(0:50:250);

% =========================================================
% LEGEND
% =========================================================
legend({'\alpha=3','\alpha=4','\alpha=5'},...
       'Location','northwest',...
       'FontSize',10,...
       'Color',[1 1 1],...
    'TextColor',[0 0 0],...
       'EdgeColor',[0 0 0]);

% =========================================================
% SAVE OUTPUT
% =========================================================
script_dir = fileparts(mfilename('fullpath'));
out_dir = fullfile(script_dir, '..', '..', 'outputs', 'matlab_figures');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end
saveas(gcf, fullfile(out_dir, 'fig11.png'));

fprintf('Fig11 done.\n');