Shader "Custom/HexagonTextureBlend"
{
    Properties
    {
        [HideInInspector] _MainTex ("", 2D) = "white" {}
        _CenterTex ("Center Texture", 2D) = "white" {}
        _EdgeTex0 ("Edge 0 (Top-Left)", 2D) = "white" {}
        _EdgeTex1 ("Edge 1 (Top-Right)", 2D) = "white" {}
        _EdgeTex2 ("Edge 2 (Right)", 2D) = "white" {}
        _EdgeTex3 ("Edge 3 (Bottom-Right)", 2D) = "white" {}
        _EdgeTex4 ("Edge 4 (Bottom-Left)", 2D) = "white" {}
        _EdgeTex5 ("Edge 5 (Left)", 2D) = "white" {}
        _CenterRadius ("Center Radius", Range(0, 1)) = 0.3
        _EdgeRadius ("Edge Radius", Range(0, 1)) = 0.5
        _TransitionWidth ("Transition Width", Range(0.01, 0.5)) = 0.1
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" }
        LOD 100

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"

            static const float2 HEX_EDGE_CENTERS[6] = {
                float2(0.2835, 0.875),
                float2(0.7165, 0.875),
                float2(0.933, 0.5),
                float2(0.7165, 0.125),
                float2(0.2835, 0.125),
                float2(0.067, 0.5)
            };

            static const float2 HEX_CENTER = float2(0.5, 0.5);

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

            sampler2D _MainTex;
            sampler2D _CenterTex;
            sampler2D _EdgeTex0;
            sampler2D _EdgeTex1;
            sampler2D _EdgeTex2;
            sampler2D _EdgeTex3;
            sampler2D _EdgeTex4;
            sampler2D _EdgeTex5;
            float4 _CenterTex_ST;
            float4 _EdgeTex0_ST;
            float4 _EdgeTex1_ST;
            float4 _EdgeTex2_ST;
            float4 _EdgeTex3_ST;
            float4 _EdgeTex4_ST;
            float4 _EdgeTex5_ST;
            float _CenterRadius;
            float _EdgeRadius;
            float _TransitionWidth;

            float GetInfluence(float dist, float radius, float halfWidth)
            {
                return 1.0 - smoothstep(radius - halfWidth, radius + halfWidth, dist);
            }

            v2f vert(appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                return o;
            }

            fixed4 frag(v2f i) : SV_Target
            {
                float2 uv = i.uv;
                float halfWidth = _TransitionWidth * 0.5;

                float distToCenter = distance(uv, HEX_CENTER);
                float centerInfluence = GetInfluence(distToCenter, _CenterRadius, halfWidth) * 2.0;

                fixed4 centerColor = tex2D(_CenterTex, TRANSFORM_TEX(uv, _CenterTex));

                fixed4 edgeColor0 = tex2D(_EdgeTex0, TRANSFORM_TEX(uv, _EdgeTex0));
                fixed4 edgeColor1 = tex2D(_EdgeTex1, TRANSFORM_TEX(uv, _EdgeTex1));
                fixed4 edgeColor2 = tex2D(_EdgeTex2, TRANSFORM_TEX(uv, _EdgeTex2));
                fixed4 edgeColor3 = tex2D(_EdgeTex3, TRANSFORM_TEX(uv, _EdgeTex3));
                fixed4 edgeColor4 = tex2D(_EdgeTex4, TRANSFORM_TEX(uv, _EdgeTex4));
                fixed4 edgeColor5 = tex2D(_EdgeTex5, TRANSFORM_TEX(uv, _EdgeTex5));

                float dist0 = distance(uv, HEX_EDGE_CENTERS[0]);
                float dist1 = distance(uv, HEX_EDGE_CENTERS[1]);
                float dist2 = distance(uv, HEX_EDGE_CENTERS[2]);
                float dist3 = distance(uv, HEX_EDGE_CENTERS[3]);
                float dist4 = distance(uv, HEX_EDGE_CENTERS[4]);
                float dist5 = distance(uv, HEX_EDGE_CENTERS[5]);

                float inf0 = GetInfluence(dist0, _EdgeRadius, halfWidth);
                float inf1 = GetInfluence(dist1, _EdgeRadius, halfWidth);
                float inf2 = GetInfluence(dist2, _EdgeRadius, halfWidth);
                float inf3 = GetInfluence(dist3, _EdgeRadius, halfWidth);
                float inf4 = GetInfluence(dist4, _EdgeRadius, halfWidth);
                float inf5 = GetInfluence(dist5, _EdgeRadius, halfWidth);

                fixed4 blended = centerColor * centerInfluence
                    + edgeColor0 * inf0 + edgeColor1 * inf1 + edgeColor2 * inf2
                    + edgeColor3 * inf3 + edgeColor4 * inf4 + edgeColor5 * inf5;

                float totalWeight = centerInfluence + inf0 + inf1 + inf2 + inf3 + inf4 + inf5;
                blended /= max(totalWeight, 0.0001);

                return blended;
            }
            ENDCG
        }
    }
}
