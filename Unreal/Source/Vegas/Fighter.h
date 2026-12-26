#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "Fighter.generated.h"

UCLASS()
class VEGAS_API AFighter : public AActor {
 GENERATED_BODY()
public:
 AFighter();
 void Dress(bool Enemy);
 void Pose(float Time,float Walk,float Punch,float Kick,float Guard,float Hurt,bool Down);
private:
 UPROPERTY() TObjectPtr<class USkeletalMeshComponent> Body;
 UPROPERTY() TArray<TObjectPtr<class UAnimSequence>> Clips;
 UPROPERTY() TArray<TObjectPtr<class UStaticMeshComponent>> Parts;
 int32 Playing=-1;
};
