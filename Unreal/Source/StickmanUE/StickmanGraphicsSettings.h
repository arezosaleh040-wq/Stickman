#pragma once

#include "CoreMinimal.h"
#include "Kismet/BlueprintFunctionLibrary.h"
#include "StickmanGraphicsSettings.generated.h"

/**
 * Applies one of the project's scalability presets.
 * QualityLevel: 0 = Low, 1 = Medium, 2 = High, 3 = Epic.
 */
UCLASS()
class STICKMANUE_API UStickmanGraphicsSettings : public UBlueprintFunctionLibrary
{
    GENERATED_BODY()

public:
    UFUNCTION(BlueprintCallable, Category = "Stickman|Graphics")
    static void ApplyGraphicsPreset(int32 QualityLevel);
};
