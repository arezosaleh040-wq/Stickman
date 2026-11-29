#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "StickmanSkyController.generated.h"

class UDirectionalLightComponent;
class USkyAtmosphereComponent;
class USkyLightComponent;
class UExponentialHeightFogComponent;
class UVolumetricCloudComponent;
class UMaterialInterface;

/**
 * Runtime sky and sun rig for the Stickman outdoor level.
 * Place one instance in the level. Assign a volumetric cloud material in the editor.
 */
UCLASS()
class STICKMANUE_API AStickmanSkyController : public AActor
{
    GENERATED_BODY()

public:
    AStickmanSkyController();

    virtual void Tick(float DeltaSeconds) override;

    UFUNCTION(BlueprintCallable, Category = "Stickman|Sky")
    void SetTimeOfDay(float NormalizedTime);

protected:
    virtual void BeginPlay() override;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Sky")
    TObjectPtr<UDirectionalLightComponent> SunLight;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Sky")
    TObjectPtr<USkyAtmosphereComponent> SkyAtmosphere;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Sky")
    TObjectPtr<USkyLightComponent> SkyLight;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Sky")
    TObjectPtr<UExponentialHeightFogComponent> HeightFog;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Sky")
    TObjectPtr<UVolumetricCloudComponent> VolumetricClouds;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Sky")
    bool bRunDayNightCycle = false;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Sky", meta = (ClampMin = "0.01", ClampMax = "120.0"))
    float FullDayDurationMinutes = 20.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Sky", meta = (ClampMin = "0.0", ClampMax = "1.0"))
    float StartingTimeOfDay = 0.32f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Sky")
    TObjectPtr<UMaterialInterface> CloudMaterial;

private:
    float TimeOfDay = 0.32f;
    void UpdateSunAndSky();
};
