using UnrealBuildTool;
public class VegasEditorTarget : TargetRules {
 public VegasEditorTarget(TargetInfo Target) : base(Target) {
  Type=TargetType.Editor;
  DefaultBuildSettings=BuildSettingsVersion.V5;
  ExtraModuleNames.Add("Vegas");
 }
}
