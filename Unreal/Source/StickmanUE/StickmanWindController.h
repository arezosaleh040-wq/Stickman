#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "StickmanWindController.generated.h"

class UMaterialParameterCollection;
class UMaterialParameterCollectionInstance;

/**
 * Drives global wind parameters used by foliage materials.
 * The foliage material must use World Position Offset to turn these values
 * into visible leaf and branch movement.
 */
UCLASS()
class STICKMANUE_API AStickmanWindController : public AActor
{
    GENERATED_BODY()

public:
    AStickmanWindController();

    virtual void Tick(float DeltaSeconds) override;

protected:
    virtual void BeginPlay() override;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Wind")
    TObjectPtr<UMaterialParameterCollection> WindCollection;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Wind", meta = (ClampMin = "0.0", ClampMax = "3.0"))
    float WindStrength = 0.65f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Wind", meta = (ClampMin = "0.0", ClampMax = "1.0"))
    float GustAmount = 0.25f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Wind")
    FVector WindDirection = FVector(1.0f, 0.25f, 0.0f);

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Wind")
    float GustSpeed = 0.35f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Wind")
    FName StrengthParameter = TEXT("WindStrength");

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Wind")
    FName DirectionParameter = TEXT("WindDirection");

private:
    UPROPERTY(Transient)
    TObjectPtr<UMaterialParameterCollectionInstance> CollectionInstance;

    float WindTime = 0.0f;
};
