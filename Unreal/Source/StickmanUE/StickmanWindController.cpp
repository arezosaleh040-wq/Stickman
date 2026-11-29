#include "StickmanWindController.h"
#include "Engine/World.h"
#include "Materials/MaterialParameterCollection.h"
#include "Materials/MaterialParameterCollectionInstance.h"

AStickmanWindController::AStickmanWindController()
{
    PrimaryActorTick.bCanEverTick = true;
    PrimaryActorTick.TickGroup = TG_DuringPhysics;
}

void AStickmanWindController::BeginPlay()
{
    Super::BeginPlay();

    if (WindCollection && GetWorld())
    {
        CollectionInstance = GetWorld()->GetParameterCollectionInstance(WindCollection);
        if (CollectionInstance)
        {
            CollectionInstance->SetVectorParameterValue(
                DirectionParameter,
                FLinearColor(WindDirection.X, WindDirection.Y, WindDirection.Z, 0.0f));
            CollectionInstance->SetScalarParameterValue(StrengthParameter, WindStrength);
        }
    }
}

void AStickmanWindController::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);

    if (!CollectionInstance)
    {
        return;
    }

    WindTime += DeltaSeconds;
    const float SlowSway = 0.78f + 0.22f * FMath::Sin(WindTime * GustSpeed);
    const float Gust = 1.0f + GustAmount * FMath::Max(0.0f, FMath::Sin(WindTime * GustSpeed * 2.7f));
    const float CurrentStrength = WindStrength * SlowSway * Gust;

    CollectionInstance->SetScalarParameterValue(StrengthParameter, CurrentStrength);
    CollectionInstance->SetVectorParameterValue(
        DirectionParameter,
        FLinearColor(WindDirection.X, WindDirection.Y, WindDirection.Z, 0.0f));
}
