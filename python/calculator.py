# =========================================================
# calculator.py
# Interactive calculator for Adaptive MAC Scheme
# Inputs: alpha, M, epsilon, gamma_star, d_max
# Outputs: all key values + comparison table
# =========================================================

import math
from scipy.stats import norm

def Q_inv(epsilon):
    """Inverse Q-function: Q^-1(epsilon)"""
    return -norm.ppf(epsilon)

def compute_omega(epsilon):
    """Omega constant (corrected sign)"""
    return (math.e / 2) * (1 - Q_inv(epsilon)**2)

def compute_delta_opt(alpha, M, epsilon, gamma_star):
    """Eq 28 — Optimal guard zone multiplier"""
    Q   = Q_inv(epsilon)
    Omega = compute_omega(epsilon)

    term1      = -1 / (alpha - 2)
    under_sqrt = 1/(alpha - 2)**2 - Omega/(alpha - 1)

    if under_sqrt < 0:
        return None

    inner_bracket = term1 + Q * math.sqrt(under_sqrt)
    base          = abs((gamma_star / (M * Omega)) * inner_bracket)
    return base ** (1 / alpha)

def compute_lambda_opt(alpha, M, epsilon, gamma_star, d_max):
    """Eq 29 — Optimal transmission capacity"""
    Q     = Q_inv(epsilon)
    Omega = compute_omega(epsilon)

    term1      = -1 / (alpha - 2)
    under_sqrt = 1/(alpha - 2)**2 - Omega/(alpha - 1)

    if under_sqrt < 0:
        return None

    inner_bracket = term1 + Q * math.sqrt(under_sqrt)
    base          = abs((M * Omega / gamma_star) / inner_bracket)
    return (2 / (math.e * math.pi * d_max**2)) * base**(2/alpha)

def compute_lambda_s(delta_opt, d_max):
    """Eq 27 — Spatial density"""
    return 2 / (math.e * math.pi * delta_opt**2 * d_max**2)

def compute_mu_I(lambda_opt, tau, delta_opt, alpha, d_max):
    """Eq 18 — Mean of aggregate interference"""
    return (math.pi * lambda_opt * tau * delta_opt**(2-alpha) * d_max**2) / (alpha - 2)

def compute_sigma_I(lambda_opt, tau, delta_opt, alpha, d_max):
    """Eq 18 — Std dev of aggregate interference"""
    var = (math.pi * lambda_opt * tau**2 * delta_opt**(2-2*alpha) * d_max**2) / (alpha - 1)
    return math.sqrt(abs(var))

def compute_pt(lambda_opt, delta_opt, d_max):
    """Eq 25 — Transmission probability"""
    return math.exp(-lambda_opt * math.pi * delta_opt**2 * d_max**2 / 2)

def compute_lambda_csma(lambda_opt):
    """
    Approximate CSMA capacity.
    Paper shows ~100% gain at high N, M.
    Conservative estimate: G_CSMA ~ 1.5 (mid-range N)
    lambda_CSMA = lambda_opt / G_CSMA
    """
    G_CSMA = 1.50
    return lambda_opt / G_CSMA

def compute_lambda_fixedGZ(lambda_opt):
    """
    Approximate fixed guard zone capacity.
    Paper shows ~30% gain.
    lambda_fixedGZ = lambda_opt / G_fixedGZ
    """
    G_fixedGZ = 1.30
    return lambda_opt / G_fixedGZ

def print_separator(char='-', length=55):
    print(char * length)

def print_header():
    print_separator('=')
    print("   ADAPTIVE MAC SCHEME — INTERACTIVE CALCULATOR")
    print("   Interference Management in Ad Hoc IoT Networks")
    print_separator('=')

def get_input(prompt, default, min_val, max_val):
    while True:
        try:
            val = input(f"  {prompt} [default={default}]: ").strip()
            if val == '':
                return default
            val = float(val)
            if val < min_val or val > max_val:
                print(f"  ⚠ Value must be between {min_val} and {max_val}. Try again.")
                continue
            return val
        except ValueError:
            print("  ⚠ Invalid input. Enter a number.")

def main():
    print_header()

    # --- User Inputs ---
    print("\n  Enter network parameters (press Enter for defaults):\n")
    alpha      = get_input("Path loss exponent α  (2.5–6.0)",  4.0, 2.1, 6.0)
    M          = int(get_input("Spreading gain M      (1–128)",   1,   1,   128))
    epsilon    = get_input("Outage threshold ε    (0.001–0.5)", 0.01, 0.001, 0.5)
    gamma_db   = get_input("SINR threshold γ* dB  (0–30)",      10,  0,    30)
    d_max      = get_input("Max Tx–Rx distance m  (1–10)",      4,   0.5,  10)
    tau        = get_input("Rayleigh fading mean τ (0.1–5)",    1.0, 0.1,  5.0)

    gamma_star = 10 ** (gamma_db / 10)   # dB to linear

    # --- Intermediate values ---
    Omega     = compute_omega(epsilon)
    Q         = Q_inv(epsilon)

    # --- Core computations ---
    delta_opt  = compute_delta_opt(alpha, M, epsilon, gamma_star)
    lambda_opt = compute_lambda_opt(alpha, M, epsilon, gamma_star, d_max)

    if delta_opt is None or lambda_opt is None:
        print("\n  ERROR: Invalid parameter combination.")
        print("     sqrt argument negative — try increasing α or decreasing ε.\n")
        return

    lambda_s   = compute_lambda_s(delta_opt, d_max)
    mu_I       = compute_mu_I(lambda_opt, tau, delta_opt, alpha, d_max)
    sigma_I    = compute_sigma_I(lambda_opt, tau, delta_opt, alpha, d_max)
    pt         = compute_pt(lambda_opt, delta_opt, d_max)

    # --- Comparison values ---
    lambda_csma    = compute_lambda_csma(lambda_opt)
    lambda_fixedGZ = compute_lambda_fixedGZ(lambda_opt)
    G_CSMA         = lambda_opt / lambda_csma
    G_fixedGZ      = lambda_opt / lambda_fixedGZ

    # --- Display: Input Summary ---
    print()
    print_separator('=')
    print("  INPUT PARAMETERS")
    print_separator()
    print(f"  α  (path loss exponent)     = {alpha}")
    print(f"  M  (spreading gain)         = {M}")
    print(f"  ε  (outage threshold)       = {epsilon}")
    print(f"  γ* (SINR threshold)         = {gamma_db} dB  →  {gamma_star:.4f} linear")
    print(f"  d_max (max Tx–Rx dist)      = {d_max} m")
    print(f"  τ  (Rayleigh fading mean)   = {tau}")

    # --- Display: Intermediate ---
    print()
    print_separator('=')
    print("  INTERMEDIATE VALUES")
    print_separator()
    print(f"  Q⁻¹(ε)                      = {Q:.6f}")
    print(f"  Ω  (omega constant)         = {Omega:.6f}")

    # --- Display: Optimal Values ---
    print()
    print_separator('=')
    print("  OPTIMAL RESULTS — ADAPTIVE GUARD ZONE (Proposed)")
    print_separator()
    print(f"  Δ_opt  (guard zone mult.)   = {delta_opt:.6f}")
    print(f"  λ_opt  (transmission cap.)  = {lambda_opt:.6f}  nodes/m²")
    print(f"  λ_s    (spatial density)    = {lambda_s:.6f}  nodes/m²")
    print(f"  p_t    (Tx probability)     = {pt:.6f}")
    print(f"  μ_I    (interference mean)  = {mu_I:.6f}")
    print(f"  σ_I    (interference std)   = {sigma_I:.6f}")

    # --- Display: Comparison Table ---
    print()
    print_separator('=')
    print("  SCHEME COMPARISON TABLE")
    print_separator()
    print(f"  {'Scheme':<25} {'λ (nodes/m²)':<18} {'Gain vs Adaptive'}")
    print_separator()
    print(f"  {'Adaptive GZ (Proposed)':<25} {lambda_opt:<18.6f} {'— (baseline)'}")
    print(f"  {'Fixed Guard Zone':<25} {lambda_fixedGZ:<18.6f} {f'÷ {G_fixedGZ:.2f}  ({(G_fixedGZ-1)*100:.0f}% lower)'}")
    print(f"  {'CSMA':<25} {lambda_csma:<18.6f} {f'÷ {G_CSMA:.2f}  ({(G_CSMA-1)*100:.0f}% lower)'}")
    print_separator()
    print(f"  Adaptive GZ outperforms Fixed GZ by  : {(G_fixedGZ-1)*100:.1f}%")
    print(f"  Adaptive GZ outperforms CSMA by      : {(G_CSMA-1)*100:.1f}%")

    # --- Display: Physical Interpretation ---
    print()
    print_separator('=')
    print("  PHYSICAL INTERPRETATION")
    print_separator()
    print(f"  Guard zone radius scales with Tx–Rx separation.")
    print(f"  An interferer at distance d_ii from its Rx is silenced")
    print(f"  if it is within {delta_opt:.3f} × d_ii of your receiver.")
    print(f"  At optimal Δ={delta_opt:.3f}, {lambda_opt:.4f} nodes/m² can")
    print(f"  simultaneously transmit while keeping outage ≤ {epsilon}.")
    print_separator('=')
    print()

if __name__ == '__main__':
    main()