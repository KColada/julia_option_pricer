"""
Geometric Brownian Motion (GBM) Asset Path Simulation

Simulates and plots sample future price trajectories for a single underlying 
asset under risk-neutral dynamics:
    dS_t = r * S_t * dt + sigma * S_t * dW_t

Parameters:
    - S0: Initial asset price (£)
    - r: Risk-free interest rate
    - sigma: Annualized volatility
    - T: Time horizon (years)
    - steps: Number of discrete time steps

Outputs:
    - Displays and saves a plot of simulated price paths ('gbm_paths.png').
"""

# 1. Load packages 
using Plots
using Distributions
using Random

# Lock the random number generator, remove to randomise each time you run the code
Random.seed!(42)

# 2. Define a function to simulate ONE price path
function simulate_gbm_path(S0, r, sigma, T, steps)
   
    @assert S0 > 0 "Initial stock price (S0) must be strictly positive"
    @assert sigma >= 0 "Volatility (sigma) cannot be negative"
    @assert T > 0 "Time horizon (T) must be strictly positive"
    @assert steps >= 1 "Number of steps must be at least 1"
   
    dt = T / steps
    prices = zeros(steps + 1) # Pre-allocate array (just like MATLAB!)
    prices[1] = S0            # 1-based indexing, just like MATLAB
    
    # Standard normal distribution N(0,1)
    normal_dist = Normal(0, 1)
    
    # In Julia, writing a standard 'for' loop is super fast!
    for t in 1:steps
        Z = rand(normal_dist) # Draw one random standard normal number
        drift = (r - 0.5 * sigma^2) * dt
        shock = sigma * sqrt(dt) * Z
        prices[t + 1] = prices[t] * exp(drift + shock)
    end
    
    return prices
end

# 3. Set model parameters (e.g., 1-year horizon, 252 trading days)
S0 = 100.0      # Initial stock price (£100)
r = 0.045       # Risk-free rate (4.5%)
sigma = 0.20    # Volatility (20%)
T = 1.0         # Time in years
steps = 252     # Daily steps

# 4. Run simulations with a larger canvas and clear labels
time_grid = range(0, T, length = steps + 1)

# Increase size to (900, 550) pixels and place the legend in the top-left
p = plot(
    title = "Simulated Future Price Paths for a Single Stock (GBM)",
    xlabel = "Time (Years)",
    ylabel = "Stock Price (£)",
    size = (900, 550),        # Makes the output image much larger and sharper
    legend = :best,           # Turns the legend back on
    lw = 1.5                  # Slightly thicker lines for readability
)

# Plot 10 paths so the legend stays clean and readable
for i in 1:10
    path = simulate_gbm_path(S0, r, sigma, T, steps)
    plot!(p, time_grid, path, label = "Scenario $i", alpha = 0.8)
end

# Add a dashed horizontal reference line for the starting price (£100)
hline!(p, [S0], label = "Initial Price (£100)", color = :black, linestyle = :dash, lw = 2)

display(p)


# --- Sanity Checks ---
using Test

test_path = simulate_gbm_path(S0, r, sigma, T, steps)

@testset "Part 1: GBM Path Sanity Checks" begin
    @test length(test_path) == steps + 1      # Array length matches time grid
    @test test_path[1] == S0                  # Path starts at exact spot price
    @test all(test_path .> 0)                 # GBM prices must remain strictly positive
    @test all(isfinite.(test_path))           # No NaN or Inf values generated
end