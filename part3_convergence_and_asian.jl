"""
Monte Carlo Convergence Analysis & Asian Option Pricer

1. Demonstrates convergence of the Monte Carlo European call estimate toward
   the analytical Black-Scholes benchmark as sample size N increases.
2. Extends the simulator to price a path-dependent Arithmetic Asian Call 
   option, where the payoff depends on the average asset price over time.
3. Validates parameter inputs with @assert and financial bounds with @test.

Outputs:
    - Displays and saves a convergence plot ('mc_convergence.png').
    - Prints the European and Asian call option prices to the console.
    - Runs automated unit tests verifying no-arbitrage and convergence bounds.
"""

using Distributions
using Statistics
using Random
using Plots
using Test

Random.seed!(42)

# 1. Exact Black-Scholes Benchmark
function bs_european_call(S0, K, r, sigma, T)
    @assert S0 > 0 "Initial stock price (S0) must be positive"
    @assert K > 0 "Strike price (K) must be positive"
    @assert sigma >= 0 "Volatility (sigma) cannot be negative"
    @assert T > 0 "Time to maturity (T) must be positive"

    d1 = (log(S0 / K) + (r + 0.5 * sigma^2) * T) / (sigma * sqrt(T))
    d2 = d1 - sigma * sqrt(T)
    N = Normal(0, 1)
    return S0 * cdf(N, d1) - K * exp(-r * T) * cdf(N, d2)
end

# 2. European Call Pricer
function mc_european_call(S0, K, r, sigma, T, num_sims)
    @assert S0 > 0 "Initial stock price (S0) must be positive"
    @assert K > 0 "Strike price (K) must be positive"
    @assert sigma >= 0 "Volatility (sigma) cannot be negative"
    @assert T > 0 "Time to maturity (T) must be positive"
    @assert num_sims >= 1 "Number of simulations must be at least 1"

    payoff_sum = 0.0
    normal_dist = Normal(0, 1)
    drift = (r - 0.5 * sigma^2) * T
    vol_sqrt_T = sigma * sqrt(T)
    
    for i in 1:num_sims
        ST = S0 * exp(drift + vol_sqrt_T * rand(normal_dist))
        payoff_sum += max(ST - K, 0.0)
    end
    
    return exp(-r * T) * (payoff_sum / num_sims)
end

# 3. Path-Dependent Asian Call Pricer
function mc_asian_call(S0, K, r, sigma, T, steps, num_sims)
    @assert S0 > 0 "Initial stock price (S0) must be positive"
    @assert K > 0 "Strike price (K) must be positive"
    @assert sigma >= 0 "Volatility (sigma) cannot be negative"
    @assert T > 0 "Time to maturity (T) must be positive"
    @assert steps >= 1 && num_sims >= 1 "Steps and simulations must be at least 1"

    payoff_sum = 0.0
    normal_dist = Normal(0, 1)
    dt = T / steps
    drift = (r - 0.5 * sigma^2) * dt
    vol_sqrt_dt = sigma * sqrt(dt)
    
    for i in 1:num_sims
        current_price = S0
        price_sum = 0.0
        
        for t in 1:steps
            current_price *= exp(drift + vol_sqrt_dt * rand(normal_dist))
            price_sum += current_price
        end
        
        avg_price = price_sum / steps
        payoff_sum += max(avg_price - K, 0.0)
    end
    
    return exp(-r * T) * (payoff_sum / num_sims)
end

# --- Parameters ---
S0 = 100.0
K = 105.0
r = 0.045
sigma = 0.20
T = 1.0
steps = 252

# --- Part A: Convergence Analysis ---
bs_exact = bs_european_call(S0, K, r, sigma, T)
sim_counts = [100, 500, 1_000, 5_000, 10_000, 25_000, 50_000, 100_000]
mc_estimates = [mc_european_call(S0, K, r, sigma, T, n) for n in sim_counts]

p = plot(
    sim_counts,
    mc_estimates,
    xscale = :log10,
    marker = :circle,
    lw = 2,
    label = "Monte Carlo Estimate",
    title = "Monte Carlo Convergence to Black-Scholes Price",
    xlabel = "Number of Simulations (Log Scale)",
    ylabel = "Option Price (£)",
    size = (900, 500),
    legend = :bottomright
)

hline!(p, [bs_exact], label = "Black-Scholes Exact (£$(round(bs_exact, digits=2)))", color = :red, linestyle = :dash, lw = 2)
display(p)
savefig(p, "mc_convergence.png")

# --- Part B: Asian Option Price ---
asian_price = mc_asian_call(S0, K, r, sigma, T, steps, 50_000)
println("European Call Price (Exact): £", round(bs_exact, digits=4))
println("Asian Call Price (50k sims): £", round(asian_price, digits=4))

# --- Part C: Financial Sanity & Convergence Tests ---
@testset "Part 3: Convergence & Asian Option Tests" begin
    # 1. Final 100k simulation converges within £0.05 of exact Black-Scholes
    @test isapprox(mc_estimates[end], bs_exact, atol = 0.05)

    # 2. Asian option satisfies non-negativity and upper bound (0 <= C_asian <= S0)
    @test 0.0 <= asian_price <= S0

    # 3. Path-averaging reduces effective volatility: Asian call <= European call
    @test asian_price <= bs_exact

    # 4. Single-step Asian option (steps = 1) matches European option payoff structure
    asian_1step = mc_asian_call(S0, K, r, sigma, T, 1, 100_000)
    @test isapprox(asian_1step, bs_exact, atol = 0.05)
end
