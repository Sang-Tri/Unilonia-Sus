Shader "Hidden/Spout/Blit"
{
    Properties
    {
        _MainTex("", 2D) = "white" {}
    }

    CGINCLUDE

    #include "UnityCG.cginc"

    sampler2D _MainTex;
    fixed _ClearAlpha;

    struct v2f_img_custom
    {
        float4 pos : SV_POSITION;
        float2 uv  : TEXCOORD0;
        UNITY_VERTEX_OUTPUT_STEREO
    };

    v2f_img_custom vert_yflip(appdata_img v)
    {
        v2f_img_custom o;
        UNITY_SETUP_INSTANCE_ID(v);
        UNITY_INITIALIZE_OUTPUT(v2f_img_custom, o);

        o.pos = UnityObjectToClipPos(v.vertex);
        o.uv = float2(v.texcoord.x, 1 - v.texcoord.y);

        // Fix: unconditionally assign SV_RenderTargetArrayIndex
        UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);

        return o;
    }

    fixed4 frag_sender(v2f_img_custom i) : SV_Target
    {
        fixed4 col = tex2D(_MainTex, i.uv);
        col.a = saturate(col.a + _ClearAlpha);
        return col;
    }

    fixed4 frag_receiver(v2f_img_custom i) : SV_Target
    {
        fixed4 col = tex2D(_MainTex, i.uv);
        #if !defined(UNITY_COLORSPACE_GAMMA)
        col.rgb = GammaToLinearSpace(col.rgb);
        #endif
        return col;
    }

    ENDCG

    SubShader
    {
        Cull Off ZWrite Off ZTest Always
        Pass
        {
            CGPROGRAM
            #pragma vertex vert_yflip
            #pragma fragment frag_sender
            ENDCG
        }
        Pass
        {
            CGPROGRAM
            #pragma vertex vert_yflip
            #pragma fragment frag_receiver
            #pragma multi_compile _ UNITY_COLORSPACE_GAMMA
            ENDCG
        }
    }
}
