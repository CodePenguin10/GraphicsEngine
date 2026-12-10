#include "uniforms.hlsli"
#include "Lighting.hlsli"
#include "utils.hlsli"
 
Texture2D<float4> basemap_texture : register(t0, FRAGMENT_TEXTURE_SPACE);
SamplerState basemap_sampler : register(s0, FRAGMENT_TEXTURE_SPACE);
 
cbuffer FrameUniforms : register(FRAME_SLOT, FRAGMENT_UNIFORM_SPACE)
{
    Frame frame;
}

cbuffer lightUniforms : register(LIGHT_SLOT, FRAGMENT_UNIFORM_SPACE)
{
    Lights lights;
};

cbuffer MaterialUniforms : register(MATERIAL_SLOT, FRAGMENT_UNIFORM_SPACE)
{
    Material material;
};

struct Input
{
    float2 texcoord : TEXCOORD0;
    float4 position : SV_Position;
};

float4 main(Input input) : SV_Target0
{
    float2 uv = input.texcoord;
    
    // wave
    if (material.iparams[0] & WAVE) uv.x = uv.x + sin((frame.time * 3.0) + (uv.y * 20.0)) * 0.01;
    
    // pixelate
    if (material.iparams[0] & PIXELATE) uv = floor(uv * 400) / 400;
    
    
    float3 color = basemap_texture.Sample(basemap_sampler, uv).rgb;
   
    //invert
    if (material.iparams[0] & INVERT) color = float3(1, 1, 1) - color;
    
    // grayscale
    if (material.iparams[0] & GRAYSCALE) color = dot(color, float3(0.299, 0.587, 0.114));
    
    //tint
    if (material.iparams[0] & TINT) color *= material.baseColor.rgb;
    
    //brightness
    //color *= material.params[1];
    
    // scanline
    if (material.iparams[0] & SCANLINE)
    {
        if (fmod(input.position.y, 5.0) < 2.0) color *= 0.5;
    }
    
    // vignette
    if (material.iparams[0] & VIGNETTE)
    {
        float d = distance(uv, float2(0.5, 0.5));
        color *= 1.0 - smoothstep(0.5, 0.6, d);
    }
    
    // posterize
    if (material.iparams[0] & POSTERIZE)
    { 
        float levels = max(2.0, (float) 5);
        color = floor(color * (levels - 1.0) + 0.5) / (levels - 1.0);
    }
    
    // grain
    if (material.iparams[0] & GRAIN)
    {
        float noise = Random(input.position.xy + frame.time);
        color += (noise - 0.5) * 0.25;
    }
    
        return float4(color, 1.0);
    }
