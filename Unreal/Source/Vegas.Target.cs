using UnrealBuildTool;
public class VegasTarget : TargetRules {
 public VegasTarget(TargetInfo Target) : base(Target) {
  Type=TargetType.Game;
  DefaultBuildSettings=BuildSettingsVersion.V5;
  ExtraModuleNames.Add("Vegas");
 }
}
