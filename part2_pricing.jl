"""
Monte Carlo European Call Option Pricer & Black-Scholes Benchmark

Estimates the fair value of a European call option by simulating terminal asset
prices under Geometric Brownian Motion and discounting the expected payoff:
    C = exp(-r * T) * E[max(S_T - K, 0)]

Validates simulation accuracy against the closed-form Black-Scholes formula
and benchmarks loop execution speed using BenchmarkTools.jl.

Parameters:
    - S0: Initial asset price (£)
    - K: Strike price (£)
    - r: Risk-free interest rate
    - sigma: Annualized volatility
    - T: Time to maturity (years)
    - num_sims: Number of Monte Carlo simulation paths

Outputs:
    - Prints the Black-Scholes price, Monte Carlo estimate, absolute pricing 
      error, and execution time benchmark to the console.
"""

using Distributions
using Statistics
using Random
using BenchmarkTools

Random.seed!(42)

# 1. Fast Monte Carlo pricer for a European Call Option
function mc_european_call(S0, K, r, sigma, T, num_sims)
    payoff_sum = 0.0
    normal_dist = Normal(0, 1)
    
    # Pre-calculate constants outside the loop for maximum speed
    drift = (r - 0.5 * sigma^2) * T
    vol_sqrt_T = sigma * sqrt(T)
    
    # Notice we don't even need daily steps for a European option—
    # we can jump straight to maturity T!
    for i in 1:num_sims
        Z = rand(normal_dist)
        ST = S0 * exp(drift + vol_sqrt_T * Z)
        payoff_sum += max(ST - K, 0.0)
    end
    
    # Discount the average payoff back to today
    return exp(-r * T) * (payoff_sum / num_sims)
end

# 2. Exact Analytical Black-Scholes Formula (for verification)
function bs_european_call(S0, K, r, sigma, T)
    d1 = (log(S0 / K) + (r + 0.5 * sigma^2) * T) / (sigma * sqrt(T))
    d2 = d1 - sigma * sqrt(T)
    N = Normal(0, 1)
    return S0 * cdf(N, d1) - K * exp(-r * T) * cdf(N, d2)
end

# 3. Parameters & Comparison
S0 = 100.0      # Spot price (£100)
K = 105.0       # Strike price (£105)
r = 0.045       # Risk-free rate (4.5%)
sigma = 0.20    # Volatility (20%)
T = 1.0         # Time to maturity (1 year)
num_sims = 100_000 # Underscores make large numbers easy to read in Julia!

bs_price = bs_european_call(S0, K, r, sigma, T)
mc_price = mc_european_call(S0, K, r, sigma, T, num_sims)

println("Black-Scholes Exact Price: £", round(bs_price, digits=4))
println("Monte Carlo (100k sims):   £", round(mc_price, digits=4))
println("Pricing Error:             £", round(abs(mc_price - bs_price), digits=4))

# 4. Benchmark how fast Julia runs 100,000 loops!
println("\nBenchmarking 100,000 simulations:")
@btime mc_european_call($S0, $K, $r, $sigma, $T, $num_sims)

using Test

@testset "Part 2: European Call Pricing & No-Arbitrage Tests" begin
    # 1. No-arbitrage bounds: max(S0 - K*exp(-rT), 0) <= C <= S0
    lower_bound = max(S0 - K * exp(-r * T), 0.0)
    @test lower_bound <= bs_price <= S0
    @test lower_bound <= mc_price <= S0

    # 2. Monte Carlo accuracy check against Black-Scholes (within £0.05)
    @test isapprox(mc_price, bs_price, atol = 0.05)

    # 3. Limiting case: Zero volatility (sigma -> 0) matches deterministic payoff
    det_price = bs_european_call(S0, K, r, 1e-9, T)
    expected_det = max(S0 - K * exp(-r * T), 0.0)
    @test isapprox(det_price, expected_det, atol = 1e-4)
end
