using Test

@testset "Site-local matrix solver" begin
    project = dirname(Base.active_project())
    mktempdir() do dir
        write(
            joinpath(dir, "dedalus.toml"),
            """
            [linear_algebra]
            MATRIX_FACTORIZER = "SiteLocalSolver"
            """
        )
        script = """
        using Dedalus

        Dedalus.register_solver!("SiteLocalSolver", Dedalus.DenseLU)
        dist = Distributor(Coordinate("x"), Float64)
        u = Field(dist; name = "u")
        rhs = Field(dist)
        rhs["g"] = 1.0
        problem = LBVP([u])
        Dedalus.add_equation!(problem, (u, rhs))
        solver = Dedalus.build_solver(problem)
        Dedalus.solve!(solver)
        @assert solver.matsolver === Dedalus.DenseLU
        @assert only(values(solver.subproblem_matsolvers)) isa Dedalus.DenseLU
        @assert only(u["g"]) ≈ 1.0
        """
        cmd = Cmd(`$(Base.julia_cmd()) --startup-file=no --project=$project -e $script`; dir)
        process = run(ignorestatus(addenv(cmd, "OMP_NUM_THREADS" => "1")))
        @test process.exitcode == 0
    end
end
