Shader "Custom/UnlitPulsingCircle"
{
    Properties
    {
        _Color ("Circle Color", Color) = (0.0, 0.8, 1.0, 1.0)
        _MinRadius ("Min Radius", Range(0.0, 0.5)) = 0.15
        _MaxRadius ("Max Radius", Range(0.0, 0.5)) = 0.45
        _Speed ("Pulse Speed", Float) = 3.0
        _Softness ("Edge Softness", Range(0.001, 0.2)) = 0.02
        [Toggle] _IsRing ("Hollow Ring Mode", Float) = 0
        _RingThickness ("Ring Thickness", Range(0.001, 0.25)) = 0.05
		_OutlineColor("Outline Color", Color) = (1,0,1,1)
		_OutlineThickness("Outline Thickness", Range(0,1)) = 0.1
    }
    SubShader
    {
		Tags {"Queue" = "Transparent" "IgnoreProjector" = "True" "RenderType" = "Transparent"}
		ZWrite Off
		Blend SrcAlpha OneMinusSrcAlpha
        Cull Off
        LOD 100

		Pass {
				//OUTLINE OVERLAY
			CGPROGRAM
				#include "UnityCG.cginc"
				#pragma vertex vert alpha
				#pragma fragment frag alpha

				fixed4 _OutlineColor;
				float _OutlineThickness;

				struct appdata {
					float4 vertex : POSITION;
					float4 normal : NORMAL;
				};

				struct v2f {
					float4 position : SV_POSITION;
				};

				v2f vert(appdata v) {
					v2f o;
					o.position = UnityObjectToClipPos(v.vertex + normalize(v.normal) * _OutlineThickness);
					return o;
				}

				fixed4 frag(v2f i) : SV_TARGET{
					return _OutlineColor;
				};
			ENDCG
		}

        Pass
        {
				//STRIPES
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
			#include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float4 vertex : SV_POSITION;
            };

            fixed4 _Color;
            float _MinRadius;
            float _MaxRadius;
            float _Speed;
            float _Softness;
            float _IsRing;
            float _RingThickness;

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                // Distance from center of UV (0.5, 0.5)
                float dist = distance(i.uv, float2(0.5, 0.5));

                // Oscillate between 0 and 1 over time
                float pulse = 0.5 * sin(_Time.y * _Speed) + 0.5;
                float currentRadius = lerp(_MinRadius, _MaxRadius, pulse);

                // Outer edge anti-aliasing
                float outerCircle = 1.0 - smoothstep(currentRadius - _Softness, currentRadius, dist);

                float alpha = outerCircle;

                // Optional hollow ring calculation
                if (_IsRing > 0.5)
                {
                    float innerRadius = max(0.0, currentRadius - _RingThickness);
                    float innerCircle = 1.0 - smoothstep(innerRadius - _Softness, innerRadius, dist);
                    alpha = outerCircle - innerCircle;
                }

                return fixed4(_Color.rgb, _Color.a * saturate(alpha));
            }
            ENDCG
        }

		
    }
}
