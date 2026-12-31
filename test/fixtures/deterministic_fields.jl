function test_sample(::Type{T}, i, variant = 1) where {T}
    value = sinpi(variant * i / 7) + cospi(i / 11)
    if T <: Complex
        return T(complex(value, cospi((variant + 1) * i / 13)))
    end
    return T(value)
end

function fill_test_field!(field, variant = 1)
    preset_layout!(field, "g")
    data = field["g"]
    for (i, index) in enumerate(eachindex(data))
        data[index] = test_sample(eltype(data), i, variant)
    end
    return nothing
end
