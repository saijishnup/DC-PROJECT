% =========================================================
% params.m — Shared Network Parameters
% Adaptive MAC Scheme for Interference Management
% =========================================================

% --- Core Parameters ---
alpha      = 4;
d_max      = 4;
epsilon    = 0.01;
gamma_star = 10;
M          = 1;
tau        = 1;
Q_inv_eps  = 2.3263;

% --- Omega (corrected sign) ---
omega = (exp(1)/2) * (1 - Q_inv_eps^2);

% --- Eq 28: delta_opt ---
term1         = -1/(alpha-2);a
under_sqrt    = (1/(alpha-2)^2) - (omega/(alpha-1));
inner_sqrt    = sqrt(under_sqrt);
inner_bracket = term1 + Q_inv_eps * inner_sqrt;
delta_opt     = abs( (gamma_star/(M*omega)) * inner_bracket )^(1/alpha);

% --- Eq 29: lambda_opt ---
lambda_opt = (2/(exp(1)*pi*d_max^2)) * ...
             abs( (M*omega/gamma_star) / inner_bracket )^(2/alpha);

% --- Eq 27: lambda_s ---
lambda_s = 2 / (exp(1) * pi * delta_opt^2 * d_max^2);

% --- Eq 18: mu_I ---
mu_I = (pi * lambda_opt * tau * (delta_opt^(2-alpha)) * d_max^2) / (alpha-2);

% --- Eq 18: sigma_I ---
sigma_I_sq = (pi * lambda_opt * (tau^2) * (delta_opt^(2-(2*alpha))) * d_max^2) / (alpha-1);
sigma_I    = sqrt(sigma_I_sq);

% --- Display ---
fprintf('================================\n');
fprintf('Network Parameters\n');
fprintf('================================\n');
fprintf('alpha      = %.4f\n',   alpha);
fprintf('d_max      = %.4f m\n', d_max);
fprintf('epsilon    = %.4f\n',   epsilon);
fprintf('gamma_star = %.4f\n',   gamma_star);
fprintf('M          = %d\n',     M);
fprintf('tau        = %.4f\n',   tau);
fprintf('--------------------------------\n');
fprintf('Derived Values\n');
fprintf('--------------------------------\n');
fprintf('Q_inv_eps  = %.6f\n',  Q_inv_eps);
fprintf('omega      = %.6f\n',  omega);
fprintf('delta_opt  = %.6f\n',  delta_opt);
fprintf('lambda_opt = %.6f\n',  lambda_opt);
fprintf('lambda_s   = %.6f\n',  lambda_s);
fprintf('mu_I       = %.6f\n',  mu_I);
fprintf('sigma_I_sq = %.6f\n',  sigma_I_sq);
fprintf('sigma_I    = %.6f\n',  sigma_I);
fprintf('================================\n');

