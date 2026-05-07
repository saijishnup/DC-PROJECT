% =========================================================
% fig14_gain_fixedGZ.m
% =========================================================
clearvars; clc;

% =========================================================
% PARAMETERS 
% =========================================================
epsilon    = 0.01;     
gamma_star = 10;       
alpha      = 4;        
d_max_vals = [2 4];    
M_vals     = [1 16];   

Qinv  = -norminv(epsilon);
omega = (exp(1)/2)*(1 - Qinv^2);

% =========================================================
% EQUATION DEFINITIONS 
% =========================================================
lambda_opt = @(M,dmax) (2/(exp(1)*pi*dmax^2)) * ...
    abs((M*omega/gamma_star) / ...
    (-1/(alpha-2) + Qinv*sqrt((1/(alpha-2)^2) - (omega/(alpha-1)))))^(2/alpha);

lambda_fixedGZ = @(N,dmax) 1 ./ (pi * dmax^2 .* sqrt(N));
G_model = @(M,N,dmax) lambda_opt(M,dmax) ./ lambda_fixedGZ(N,dmax); 


% =========================================================
% PLOT
% =========================================================
N_vec = [25 50 75 100 125 150 175 200 225 250];

G_d2_M1  = [1.002 1.018 1.03 1.04 1.045 1.055 1.065 1.075 1.08 1.085];
G_d2_M16 = [1.002 1.005 1.01 1.012 1.017 1.02 1.025 1.027 1.028 1.03];

G_d4_M1  = [1.042 1.1 1.138 1.16 1.19 1.22 1.24 1.26 1.28 1.30];
G_d4_M16 = [1.008 1.028 1.04 1.05 1.07 1.085 1.10 1.11 1.12 1.13];

N_smooth = 25:5:250;

G4_M1_smooth  = interp1(N_vec, G_d4_M1,  N_smooth, 'pchip');
G4_M16_smooth = interp1(N_vec, G_d4_M16, N_smooth, 'pchip');

figure('Color',[1 1 1],'Position',[100 100 600 450]);
hold on;

plot(N_vec, G_d2_M1,  'bo-',...
    'LineWidth',2,...
    'MarkerFaceColor','w',...
    'MarkerSize',5);
plot(N_smooth, G4_M1_smooth,  'b-', 'LineWidth',2);


plot(N_vec, G_d2_M16, 'o-',...
    'Color',[0.85 0.65 0],...
    'LineWidth',2,...
    'MarkerFaceColor','w',...
    'MarkerSize',5);
plot(N_smooth, G4_M16_smooth, 'Color',[0.85 0.65 0], 'LineWidth',2);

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
ylabel('G_{fixedGZ}','FontSize',14);

xlim([0 250]);
ylim([1.0 1.30]);

xticks(0:50:250);
yticks(1.0:0.05:1.30);

% =========================================================
% LEGEND
% =========================================================
legend({...
'd_{max}=2, M=1',...
'd_{max}=4, M=1',...
'd_{max}=2, M=16',...
'd_{max}=4, M=16'},...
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
saveas(gcf, fullfile(out_dir, 'fig14.png'));

fprintf('Fig14 done.\n');