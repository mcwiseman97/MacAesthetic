// Shaders for the Depth & Effects page. build.sh compiles this to Effects.metallib in the app's Resources.
#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// colorEffect: a moving rainbow that keeps the view's shape (its alpha).
[[ stitchable ]] half4 plasma(float2 position, half4 color, float2 size, float time) {
    float2 uv = position / size;
    float v = sin(uv.x * 9.0 + time) + sin(uv.y * 7.0 + time * 1.3) + sin((uv.x + uv.y) * 6.0 + time * 0.7);
    half3 rgb = half3(0.5 + 0.5 * sin(v + float3(0.0, 2.1, 4.2)));
    return half4(rgb * color.a, color.a);
}

// colorEffect: maps brightness onto two colours.
[[ stitchable ]] half4 duotone(float2 position, half4 color, half4 dark, half4 light) {
    half3 rgb = color.a > 0.0h ? color.rgb / color.a : half3(0.0h);
    half l = dot(rgb, half3(0.299h, 0.587h, 0.114h));
    return half4(mix(dark.rgb, light.rgb, l) * color.a, color.a);
}

// colorEffect: darkens towards the edges.
[[ stitchable ]] half4 vignette(float2 position, half4 color, float2 size, float strength) {
    float d = distance(position / size, float2(0.5));
    half k = half(1.0 - smoothstep(0.2, 0.75, d) * strength);
    return half4(color.rgb * k, color.a);
}

// colorEffect: film grain that changes every frame.
[[ stitchable ]] half4 grain(float2 position, half4 color, float time, float amount) {
    float n = fract(sin(dot(position + fract(time) * 97.0, float2(12.9898, 78.233))) * 43758.5453);
    return half4(color.rgb + half3((n - 0.5) * amount) * color.a, color.a);
}

// distortionEffect: a sine wave along x.
[[ stitchable ]] float2 wave(float2 position, float time, float amplitude, float wavelength) {
    return float2(position.x, position.y + sin(time * 4.0 + position.x / wavelength) * amplitude);
}

// distortionEffect: rings moving out from a point.
[[ stitchable ]] float2 ripple(float2 position, float2 centre, float time) {
    float2 d = position - centre;
    float dist = length(d);
    float offset = sin(dist / 6.0 - time * 6.0) * 3.0 * exp(-dist / 90.0);
    return dist > 0.0 ? position + d / dist * offset : position;
}

// layerEffect: big square pixels.
[[ stitchable ]] half4 pixelate(float2 position, SwiftUI::Layer layer, float size) {
    return layer.sample((floor(position / size) + 0.5) * size);
}

// layerEffect: red and blue pulled apart, like a cheap lens.
[[ stitchable ]] half4 chromatic(float2 position, SwiftUI::Layer layer, float amount) {
    half4 c = layer.sample(position);
    half r = layer.sample(position + float2(amount, 0.0)).r;
    half b = layer.sample(position - float2(amount, 0.0)).b;
    return half4(r, c.g, b, c.a);
}

// colorEffect: simulates colour vision deficiency (Machado, Oliveira and Fernandes 2009, full severity).
// kind 0 protanopia, 1 deuteranopia, 2 tritanopia, 3 achromatopsia.
[[ stitchable ]] half4 colorblind(float2 position, half4 color, float kind) {
    half3 c = color.a > 0.0h ? color.rgb / color.a : half3(0.0h);
    half3 out;
    if (kind < 0.5) {
        out = half3x3(half3(0.152286h, 0.114503h, -0.003882h), half3(1.052583h, 0.786281h, -0.048116h),
                      half3(-0.204868h, 0.099216h, 1.051998h)) * c;
    } else if (kind < 1.5) {
        out = half3x3(half3(0.367322h, 0.280085h, -0.011820h), half3(0.860646h, 0.672501h, 0.042940h),
                      half3(-0.227968h, 0.047413h, 0.968881h)) * c;
    } else if (kind < 2.5) {
        out = half3x3(half3(1.255528h, -0.078411h, 0.004733h), half3(-0.076749h, 0.930809h, 0.691367h),
                      half3(-0.178779h, 0.147602h, 0.303900h)) * c;
    } else {
        out = half3(dot(c, half3(0.299h, 0.587h, 0.114h)));
    }
    return half4(clamp(out, 0.0h, 1.0h) * color.a, color.a);
}
