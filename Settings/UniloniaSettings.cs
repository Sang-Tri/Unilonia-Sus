using TypeReferences;
using UnityEditor;
using UnityEngine;
using AvaloniaApplication = Avalonia.Application;
using Unilonia.Selectors;

#if UNITY_EDITOR
using UnityEditor.Compilation;
#endif

namespace Unilonia.Settings
{
    public class UniloniaSettings : ScriptableObject
    {
        private const string SettingsResourceName = "Unilonia.Settings";
        private const string SettingsFileName = SettingsResourceName + ".asset";
        private const string SettingsFolder = "Assets/Resources";
        private static string SettingsPath => $"{SettingsFolder}/{SettingsFileName}";

        [InspectorName("Application Type")]
        [CustomInherits(typeof(AvaloniaApplication))]
        public TypeReference applicationType;

        [InspectorName("Use deferred rendering")]
        public bool useDeferredRendering = true;

        public static UniloniaSettings Load()
        {
#if UNITY_EDITOR
            // Make sure the Resources folder exists
            if (!AssetDatabase.IsValidFolder(SettingsFolder))
            {
                AssetDatabase.CreateFolder("Assets", "Resources");
            }

            // Try to load from the path
            var settings = AssetDatabase.LoadAssetAtPath<UniloniaSettings>(SettingsPath);

            if (settings == null)
            {
                settings = ScriptableObject.CreateInstance<UniloniaSettings>();
                AssetDatabase.CreateAsset(settings, SettingsPath);
                AssetDatabase.SaveAssets();
            }
            return settings;

#else
            // in player mode, using Load() will always load from the Resources folder, so we don't need
            // the path, just the asset file name
            return Resources.Load<UniloniaSettings>(SettingsResourceName);
#endif
        }

#if UNITY_EDITOR
        public void OnValidate()
        {
            if (AvaloniaApplication.Current != null && AvaloniaApplication.Current.GetType() != applicationType.Type)
                CompilationPipeline.RequestScriptCompilation();
        }
#endif
    }
}
