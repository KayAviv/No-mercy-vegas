#pragma once
#include "CoreMinimal.h"
#include "GameFramework/GameModeBase.h"
#include "GameFramework/Character.h"
#include "Duel.h"
#include "VegasMode.generated.h"

UCLASS()
class VEGAS_API AVegasMode : public AGameModeBase {
 GENERATED_BODY()
public:
 AVegasMode();
 virtual void StartPlay() override;
};
UCLASS()
class VEGAS_API AVegasPlayer : public ACharacter {
 GENERATED_BODY()
public:
 AVegasPlayer();
 virtual void BeginPlay() override;
 virtual void Tick(float Dt) override;
private:
 UPROPERTY() TObjectPtr<class USpringArmComponent> Arm;
 UPROPERTY() TObjectPtr<AActor> Car;
 UPROPERTY() TObjectPtr<class AFighter> Rival;
 UPROPERTY() TObjectPtr<class AFighter> Hero;
 FVegasDuel Duel;
 bool Driving=false;
 float Yaw=0, Speed=0, Rest=0, Impact=0;
};
