#include "Fighter.h"
#include "Components/SkeletalMeshComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Animation/AnimSequence.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "Engine/SkeletalMesh.h"
#include "Engine/StaticMesh.h"
#include "UObject/Package.h"
#include "Misc/PackageName.h"

template<class T> static T* VegasAsset(const FString& Name) {
 const FString Path=TEXT("/Game/VegasArt/")+Name;
 return FPackageName::DoesPackageExist(Path)?LoadObject<T>(nullptr,*(Path+TEXT(".")+Name)):nullptr;
}
AFighter::AFighter(){
 RootComponent=CreateDefaultSubobject<USceneComponent>(TEXT("Feet"));
 Body=CreateDefaultSubobject<USkeletalMeshComponent>(TEXT("Body"));
 Body->SetupAttachment(RootComponent);
 Body->SetCollisionEnabled(ECollisionEnabled::NoCollision);
 Body->SetRelativeRotation(FRotator(0,-90,0));
 Body->SetAnimationMode(EAnimationMode::AnimationSingleNode);
}
void AFighter::Dress(bool Enemy){
 USkeletalMesh* Mesh=VegasAsset<USkeletalMesh>(Enemy?TEXT("Rival"):TEXT("Player"));
 bool Ready=Mesh!=nullptr;
 for(const TCHAR* Name:{TEXT("Idle"),TEXT("Run"),TEXT("Jab"),TEXT("Kick"),TEXT("Guard"),TEXT("Hit"),TEXT("Down")}){
  auto* Clip=VegasAsset<UAnimSequence>(Name);
  Clips.Add(Clip);
  Ready=Ready && Clip && Clip->GetSkeleton()==Mesh->GetSkeleton();
 }
 if(Ready){Body->SetSkeletalMesh(Mesh);return;}
 // Articulated proxy for collision and animation timing tests.
 UStaticMesh* Ball=LoadObject<UStaticMesh>(nullptr,TEXT("/Engine/BasicShapes/Sphere.Sphere"));
 for(int i=0;i<18;++i){
  auto* P=NewObject<UStaticMeshComponent>(this);
  P->SetupAttachment(RootComponent);
  P->SetStaticMesh(Ball);
  P->SetCollisionEnabled(ECollisionEnabled::NoCollision);
  P->RegisterComponent();
  Parts.Add(P);
  const int J=(i-4)%7;
  FLinearColor C=Enemy?FLinearColor(.32,.02,.04):FLinearColor(.025,.065,.11);
  if(i==1 || i==3 || (i>=4 && J<2)) C=FLinearColor(.017,.014,.023);
  if(i==2 || (i>=4 && J==5)) C=FLinearColor(.43,.2,.11);
  if(i>=4 && (J==2 || J==6)) C=FLinearColor(.72,.68,.58);
  if(auto* M=P->CreateDynamicMaterialInstance(0))M->SetVectorParameterValue(TEXT("Color"),C);
 }
}
void AFighter::Pose(float Time,float Walk,float Punch,float Kick,float Guard,float Hurt,bool Down){
 if(Parts.IsEmpty()){
  int I=Down?6:Hurt>.1f?5:Kick>0?3:Punch>0?2:Guard>.2f?4:Walk>.1f?1:0;
  if(Playing!=I && Clips.IsValidIndex(I)){
   Playing=I;
   Body->PlayAnimation(Clips[I],I==0||I==1||I==4);
  }
  return;
 }
 auto Limb=[&](int I,FVector A,FVector B,double R,double W=1.){
  Parts[I]->SetRelativeLocationAndRotation((A+B)*.5,FRotationMatrix::MakeFromZ(B-A).Rotator());
  Parts[I]->SetRelativeScale3D(FVector(R,R*W,(B-A).Size()+R*.55)*.01);
 };
 const double Step=Walk*FMath::Sin(Time*11);
 FVector Hip(0,0,93-4*Guard-4*FMath::Abs(Step));
 FVector Neck=Hip+FVector(6*Walk+11*Punch-16*Hurt,0,58);
 Limb(0,Hip,Neck,29,1.55);
 Limb(1,Hip-FVector(0,0,8),Hip+FVector(0,0,9),26,1.34);
 Limb(2,Neck,Neck+FVector(2,0,21),18);
 Limb(3,Neck+FVector(-2,0,17),Neck+FVector(0,0,22),19);
 for(int Side:{-1,1}){
  int I=Side<0?4:11;
  double K=Side>0?Kick:0, P=Side<0?Punch:0;
  FVector H=Hip+FVector(0,Side*10,0), Knee=H+FVector(7+Side*Step*18+K*36,0,-44+K*62);
  FVector Foot(Side*(Step*35+8)+K*78,Side*12,9+FMath::Max(0.,Side*Step)*12+K*113);
  Limb(I,H,Knee,19);Limb(I+1,Knee,Foot,14);Limb(I+2,Foot-FVector(5,0,2),Foot+FVector(16,0,-2),12);
  FVector S=Neck+FVector(0,Side*21,-9);
  FVector E=S+FVector(4-Side*Step*19+P*31+Guard*10,Side*4,-30+P*33);
  FVector Hand=S+FVector(23-Side*Step*30+P*49,-Side*6,-41+P*49+Guard*52);
  Limb(I+3,S,E,14);Limb(I+4,E,Hand,12);Limb(I+5,Hand,Hand+FVector(6,0,0),12);
  Limb(I+6,Hand,Hand+(E-Hand)*.2,12);
 }
 SetActorRotation(FRotator(Down?-87:0,GetActorRotation().Yaw,0));
}
