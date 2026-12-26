#include "VegasMode.h"
#include "VegasHUD.h"
#include "Fighter.h"
#include "Strip.h"
#include "Coupe.h"
#include "Camera/CameraComponent.h"
#include "Components/CapsuleComponent.h"
#include "Components/BoxComponent.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "GameFramework/PlayerController.h"
#include "GameFramework/SpringArmComponent.h"
#include "Engine/World.h"
#include "InputCoreTypes.h"
#include "Modules/ModuleManager.h"
IMPLEMENT_PRIMARY_GAME_MODULE(FDefaultGameModuleImpl,Vegas,"Vegas");

AVegasMode::AVegasMode(){
 HUDClass=AVegasHUD::StaticClass();
 DefaultPawnClass=AVegasPlayer::StaticClass();
}
void AVegasMode::StartPlay(){
 BuildStrip(GetWorld());
 Super::StartPlay();
}
AVegasPlayer::AVegasPlayer(){
 PrimaryActorTick.bCanEverTick=true;
 bUseControllerRotationYaw=false;
 Arm=CreateDefaultSubobject<USpringArmComponent>(TEXT("Boom"));
 Arm->SetupAttachment(RootComponent);
 Arm->SetUsingAbsoluteRotation(true);
 Arm->TargetArmLength=400;
 Arm->bEnableCameraLag=true;
 Arm->CameraLagSpeed=12;
 auto* Camera=CreateDefaultSubobject<UCameraComponent>(TEXT("Lens"));
 Camera->SetupAttachment(Arm,USpringArmComponent::SocketName);
 Camera->FieldOfView=69;
 GetCharacterMovement()->MaxWalkSpeed=535;
}
void AVegasPlayer::BeginPlay(){
 Super::BeginPlay();
 SetActorLocation(FVector(0,450,100));
 Hero=GetWorld()->SpawnActor<AFighter>();
 Rival=GetWorld()->SpawnActor<AFighter>();
 if(!Hero||!Rival)return;
 Hero->Dress(false);Rival->Dress(true);
 Rival->SetActorLocationAndRotation(FVector(700,700,2),FRotator(0,180,0));
 Car=GetWorld()->SpawnActor<AActor>();
 if(!Car)return;
 auto* Base=NewObject<UBoxComponent>(Car);
 Base->SetBoxExtent(FVector(225,98,80));
 Base->SetCollisionProfileName(TEXT("BlockAllDynamic"));
 Base->SetCollisionResponseToChannel(ECC_Camera,ECR_Ignore);
 Car->SetRootComponent(Base);
 Base->RegisterComponent();
 Car->SetActorLocation(FVector(0,230,2));
 BuildCoupe(Car);
}
void AVegasPlayer::Tick(float Dt){
 Super::Tick(Dt);
 auto* PC=Cast<APlayerController>(GetController());
 auto* UI=PC?Cast<AVegasHUD>(PC->GetHUD()):nullptr;
 if(!UI||!Hero||!Car||!Rival)return;
 const float T=GetWorld()->GetTimeSeconds();
 const float Forward=FMath::Clamp(UI->MoveX+int(PC->IsInputKeyDown(EKeys::W))-int(PC->IsInputKeyDown(EKeys::S)),-1.f,1.f);
 const float Right=FMath::Clamp(UI->MoveY+int(PC->IsInputKeyDown(EKeys::D))-int(PC->IsInputKeyDown(EKeys::A)),-1.f,1.f);
 const bool Use=UI->ConsumeAction()||PC->WasInputKeyJustPressed(EKeys::E);
 if(FMath::Abs(GetActorLocation().X)>19800 || FMath::Abs(GetActorLocation().Y)>7500 || GetActorLocation().Z< -200)SetActorLocation(FVector(0,450,100));
 const FVector Here=GetActorLocation();
 const float Distance=FVector::Dist2D(Here,Rival->GetActorLocation());
 const bool Near=Distance<365 && Rest<=0;
 const bool Door=FVector::Dist2D(Here,Car->GetActorLocation())<355;
 UI->Prompt.Reset();
 UI->Notice.Reset();
 if(Driving){
  Speed=FMath::FInterpConstantTo(Speed,Forward*(Forward>=0?2900.f:750.f),Dt,Forward==0?1100.f:900.f);
  Yaw+=(FMath::Abs(UI->Turn)>.01f?UI->Turn:Right)*Dt*80*FMath::Clamp(Speed/500.f,-1.f,1.f);
  FVector Point=Car->GetActorLocation()+FRotator(0,Yaw,0).Vector()*Speed*Dt;
  Point.X=FMath::Clamp(Point.X,-19500.,19500.);
  Point.Y=FMath::Clamp(Point.Y,-815.,815.);
  Car->SetActorLocationAndRotation(Point,FRotator(0,Yaw,0));
  SetActorLocation(Point+FVector(0,0,95));
  if(FMath::Abs(Speed)<65){
   UI->Prompt=TEXT("EXIT CAR");
   if(Use){
    Driving=false;
    Speed=0;
    SetActorLocation(Point+Car->GetActorRightVector()*202+FVector(0,0,96));
    SetActorEnableCollision(true);
    GetCharacterMovement()->SetMovementMode(MOVE_Walking);
   }
  }else UI->Notice=FString::Printf(TEXT("%.0f KM/H"),FMath::Abs(Speed)*.036f);
 }else{
  if(Rest>0){
   UI->Notice=Duel.Health<=0?TEXT("DEFEAT"):TEXT("KNOCKOUT");
   Rest-=Dt;
   if(Rest<=0){Duel=FVegasDuel{};Rival->SetActorLocation(FVector(700,700,2));}
  }
  if(Duel.Active){
   UI->Prompt=TEXT("LEAVE");
   if(Use){Duel=FVegasDuel{};Rival->SetActorLocation(FVector(700,700,2));}
  }else if(Near){
   UI->Prompt=TEXT("FIGHT");
   if(Use)Duel.Start();
  }else if(Door&&Rest<=0){
   UI->Prompt=TEXT("DRIVE");
   if(Use){
    Driving=true;
    Yaw=Car->GetActorRotation().Yaw;
    GetCharacterMovement()->DisableMovement();
    SetActorEnableCollision(false);
   }
  }
  if(Duel.Active){
   FVector Delta=Rival->GetActorLocation()-Here;
   Delta.Z=0;
   const FVector Front=Delta.GetSafeNormal();
   Yaw=Front.Rotation().Yaw-57;
   SetActorRotation(Front.Rotation());
   Rival->SetActorRotation((-Front).Rotation());
   if(Distance>138)Rival->AddActorWorldOffset(-Front*FMath::Min(245.f*Dt,Distance-138));
   if(Distance<100)Rival->AddActorWorldOffset(Front*(100-Distance));
   const float Total=Duel.Health+Duel.EnemyHealth;
   Duel.Step(Dt,Distance,UI->Punch||PC->IsInputKeyDown(EKeys::J),UI->Kick||PC->IsInputKeyDown(EKeys::K),UI->Guard||PC->IsInputKeyDown(EKeys::L));
   if(Total>Duel.Health+Duel.EnemyHealth)Impact=1;
   if(!Duel.Active)Rest=2.8f;
  }else if(!Driving)Yaw+=(UI->Turn+int(PC->IsInputKeyDown(EKeys::Right))-int(PC->IsInputKeyDown(EKeys::Left)))*Dt*125;
  if(!Driving&&Rest<=0){
   const FVector Move=FRotator(0,Yaw,0).RotateVector(FVector(Forward,Right,0)).GetClampedToMaxSize(1);
   if(!Move.IsNearlyZero()&&!Duel.Active)SetActorRotation(Move.Rotation());
   AddMovementInput(Move,Duel.Active?.36f:1.f);
  }
 }
 Impact=FMath::Max(0.f,Impact-Dt*6);
 Arm->TargetArmLength=FMath::FInterpTo(Arm->TargetArmLength,Driving?665.f:Duel.Active?340.f:385.f,Dt,6);
 Arm->SetRelativeLocation(FVector(0,0,Driving?88:46));
 Arm->SetWorldRotation(FRotator(Driving?-13:-9,Yaw,Impact*Impact*FMath::Sin(T*96)*1.8));
 Arm->SocketOffset=FVector(0,Duel.Active?62:0,0);
 Hero->SetActorHiddenInGame(Driving);
 Hero->SetActorLocationAndRotation(GetActorLocation()-FVector(0,0,GetCapsuleComponent()->GetScaledCapsuleHalfHeight()),GetActorRotation());
 Hero->Pose(T,FMath::Min(1.f,float(GetVelocity().Size2D()/410)),Duel.PunchPose,Duel.KickPose,Duel.GuardPose,Duel.HurtPose,Duel.Health<=0);
 Rival->Pose(T,Duel.Active&&Distance>140?.6f:0.f,Duel.EnemyPunchPose,0,0,Duel.EnemyHurtPose,Duel.EnemyHealth<=0);
 UI->Health=Duel.Health;UI->EnemyHealth=Duel.EnemyHealth;
 UI->Driving=Driving;UI->Fighting=Duel.Active;
 const FVector Local=FRotator(0,Yaw,0).UnrotateVector(Rival->GetActorLocation()-Here);
 UI->RadarTarget=FVector2D(Local.X,Local.Y)/1800.;
}
