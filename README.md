Monte Carlo Option Pricer in Julia

A quantitative finance project implementing Monte Carlo simulations in Julia to simulate asset price trajectories, price European and path-dependent Asian call options, and benchmark numerical accuracy and loop performance against closed-form Black-Scholes solutions.

Project Overview

1. Asset Path Simulation (part1_paths.jl)
	• Models underlying equity dynamics using Geometric Brownian Motion (GBM):
\(dS_{t}=rS_{t}\,dt+\sigma S_{t}\,dW_{t}\)
	• Generates reproducible sample trajectories (gbm_paths.png) and validates path properties (strict positivity, array dimensions, and finiteness) using Julia's Test standard library.
2. European Call Pricing & Benchmarking (part2_pricing.jl)
	• Estimates the discounted expected payoff \(C = e^{-rT}\mathbb{E}[\max(S_T - K, 0)]\) across 100,000 simulated terminal outcomes.
	• Verifies numerical accuracy against the analytical Black-Scholes formula and enforces no-arbitrage bounds (\(\max(S_0 - K e^{-rT}, 0) \le C \le S_0\)).
	• Benchmarks native Julia loop execution using BenchmarkTools.jl.
3. Convergence Analysis & Asian Option Pricing (part3_convergence_and_asian.jl)
	• Illustrates Law of Large Numbers convergence (mc_convergence.png) as sample size scales from N = 100 to N = 100,000.
	• Extends the simulator to price a path-dependent Arithmetic Asian Call Option over 252 daily trading steps, where no simple closed-form Black-Scholes solution exists.

Key Results

Using baseline parameters (S₀ = £100, K = £105, r = 4.5%, σ = 20%, T = 1 year):

Metric / Contract	Result
Black-Scholes Exact Price (European Call)
	£7.7923
Monte Carlo Estimate (100,000 simulations)
	£7.7855
Absolute Pricing Error
	£0.0067
Execution Time (100,000 simulations)
	656.9 μs (0 bytes allocated)
Arithmetic Asian Call Price (50,000 simulations, 252 steps)
	£3.4009

Key ResultsExport to Sheets
Note: Because daily price averaging dampens effective volatility over the life of the contract, the Asian call option trades at roughly half the premium of an otherwise identical European call.

Visual Outputs


Simulated Asset Price Paths


Monte Carlo Convergence to Black-Scholes


Setup & Usage


Prerequisites

• Julia 1.10+
• Required packages: Plots, Distributions, BenchmarkTools (plus built-in standard libraries Statistics, Random, and Test)

Installation

Open the Julia REPL, press ] to enter the package manager, and run:
julia
add Plots Distributions BenchmarkTools


Running the Scripts

Execute each module sequentially from the project root directory:
bash
julia part1_paths.jl
julia part2_pricing.jl
julia part3_convergence_and_asian.jl
