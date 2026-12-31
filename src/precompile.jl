@setup_workload begin
    Logging.with_logger(Logging.ConsoleLogger(stderr, Logging.Warn)) do
        @compile_workload begin
            x = Coordinate("x")
            dist = Distributor(x, Float64)
            chebyshev = ChebyshevT(x, 8, (0.0, 1.0))
            Field(dist; bases = chebyshev)

            u = Field(dist)
            f = Field(dist)
            f["g"] = 1
            problem = LBVP([u])
            add_equation!(problem, (u, f))
            solve!(build_solver(problem; matsolver = SuperluColamdFactorizedTranspose))
            u["g"]

            real_basis = RealFourier(x, 8, (0.0, 2 * pi))
            real_field = Field(dist; bases = real_basis)
            real_field["g"] = sin.(only(local_grids(dist, real_basis)))
            real_field["c"]
            real_field["g"]

            complex_dist = Distributor(x, ComplexF64)
            basis = ComplexFourier(x, 8, (0, 2 * pi))
            grid = only(local_grids(complex_dist, basis))
            u = Field(complex_dist; bases = basis)
            f = Field(complex_dist; bases = basis)
            f["g"] = sin.(grid)
            problem = IVP([u])
            add_equation!(problem, (time_derivative(u) + u, f))
            solver = build_solver(problem, "RK111"; matsolver = SuperluColamdFactorizedTranspose)
            for _ in 1:2
                step!(solver, 1.0e-5)
            end
            u["g"]
        end
    end
end
