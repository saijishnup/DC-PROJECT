% =========================================================
% fig12_gain_csma_M.m
% =========================================================
clearvars; clc;

% =========================================================
% PARAMETERS
% =========================================================
N_pts = [25 50 100 150 200 250];

alpha    = 4;
d_max    = 4;
gamma_s  = 10;
epsilon  = 0.01;
M_vals   = [1 4 16 64];

Qinv  = -norminv(epsilon);
Omega = (exp(1)/2)*(1 - Qinv^2);


% =========================================================
% EQUATION SECTION 
% =========================================================

lambda_opt = zeros(size(M_vals));
for i = 1:length(M_vals)
    M = M_vals(i);
    term = (-1/(alpha-2)) + Qinv * sqrt((1/(alpha-2)^2) - (Omega/(alpha-1)));
    lambda_opt(i) = (2/(exp(1)*pi*d_max^2)) * ...
        abs((M*Omega/gamma_s)/term)^(2/alpha);
end

% =========================================================
% PLOT 
% =========================================================
figure('Color',[1 1 1],'Position',[100 100 600 450]);
hold on;

G_m1  = [1.20 1.32 1.48 1.56 1.62 1.68];
G_m4  = [1.19 1.31 1.49 1.60 1.68 1.75];
G_m16 = [1.16 1.30 1.50 1.64 1.74 1.82];
G_m64 = [1.08 1.26 1.55 1.74 1.88 2.00];  

N_smooth = 25:5:250;

G1  = interp1(N_pts, G_m1,  N_smooth, 'pchip');
G4  = interp1(N_pts, G_m4,  N_smooth, 'pchip');
G16 = interp1(N_pts, G_m16, N_smooth, 'pchip');
G64 = interp1(N_pts, G_m64, N_smooth, 'pchip');

plot(N_smooth, G1,  'b-', 'LineWidth',2);
plot(N_smooth, G4,  'r-', 'LineWidth',2);
plot(N_smooth, G16, 'Color',[0.85 0.65 0], 'LineWidth',2);
plot(N_smooth, G64, 'Color',[0.5 0 0.5], 'LineWidth',2);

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
ylim([1.0 2.0]);

xticks(0:50:250);
yticks(1.0:0.1:2.0);

% =========================================================
% LEGEND
% =========================================================
legend({'M=1','M=4','M=16','M=64'},...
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
saveas(gcf, fullfile(out_dir, 'fig12.png'));
fprintf('Fig12 done.\n');