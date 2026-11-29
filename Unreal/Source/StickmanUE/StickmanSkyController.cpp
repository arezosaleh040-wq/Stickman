#include "StickmanSkyController.h"
#include "Components/DirectionalLightComponent.h"
#include "Components/SkyAtmosphereComponent.h"
#include "Components/SkyLightComponent.h"
#include "Components/ExponentialHeightFogComponent.h"
#include "Components/VolumetricCloudComponent.h"
#include "Materials/MaterialInterface.h"

AStickmanSkyController::AStickmanSkyController()
{
    PrimaryActorTick.bCanEverTick = true;

    USceneComponent* SceneRoot = CreateDefaultSubobject<USceneComponent>(TEXT("Root"));
    SetRootComponent(SceneRoot);

    SkyAtmosphere = CreateDefaultSubobject<USkyAtmosphereComponent>(TEXT("SkyAtmosphere"));
    SkyAtmosphere->SetupAttachment(SceneRoot);

    SunLight = CreateDefaultSubobject<UDirectionalLightComponent>(TEXT("SunLight"));
    SunLight->SetupAttachment(SceneRoot);
    SunLight->Mobility = EComponentMobility::Movable;
    SunLight->SetAtmosphereSunLight(true);
    SunLight->AtmosphereSunLightIndex = 0;
    SunLight->Intensity = 100000.0f;
    SunLight->bEnableLightShaftBloom = true;

    SkyLight = CreateDefaultSubobject<USkyLightComponent>(TEXT("SkyLight"));
    SkyLight->SetupAttachment(SceneRoot);
    SkyLight->Mobility = EComponentMobility::Movable;
    SkyLight->bRealTimeCapture = true;

    HeightFog = CreateDefaultSubobject<UExponentialHeightFogComponent>(TEXT("HeightFog"));
    HeightFog->SetupAttachment(SceneRoot);
    HeightFog->SetFogDensity(0.012f);
    HeightFog->SetFogHeightFalloff(0.2f);

    VolumetricClouds = CreateDefaultSubobject<UVolumetricCloudComponent>(TEXT("VolumetricClouds"));
    VolumetricClouds->SetupAttachment(SceneRoot);
}

void AStickmanSkyController::BeginPlay()
{
    Super::BeginPlay();
    TimeOfDay = FMath::Clamp(StartingTimeOfDay, 0.0f, 1.0f);
    if (CloudMaterial && VolumetricClouds)
    {
        VolumetricClouds->SetMaterial(CloudMaterial);
    }
    UpdateSunAndSky();
}

void AStickmanSkyController::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);

    if (bRunDayNightCycle && FullDayDurationMinutes > KINDA_SMALL_NUMBER)
    {
        TimeOfDay = FMath::Fmod(TimeOfDay + DeltaSeconds / (FullDayDurationMinutes * 60.0f), 1.0f);
        UpdateSunAndSky();
    }
}

void AStickmanSkyController::SetTimeOfDay(float NormalizedTime)
{
    TimeOfDay = FMath::Frac(NormalizedTime);
    UpdateSunAndSky();
}

void AStickmanSkyController::UpdateSunAndSky()
{
    // Noon is approximately 0.5; sunrise and sunset pass through the horizon.
    const float SunPitch = (TimeOfDay * 360.0f) - 90.0f;
    const FRotator SunRotation(-SunPitch, -35.0f, 0.0f);
    SunLight->SetWorldRotation(SunRotation);

    const float Daylight = FMath::Clamp(FMath::Sin(TimeOfDay * 2.0f * PI), 0.0f, 1.0f);
    SunLight->SetIntensity(FMath::Lerp(0.0f, 100000.0f, FMath::Pow(Daylight, 0.65f)));
    SunLight->SetLightColor(FLinearColor::LerpUsingHSV(
        FLinearColor(1.0f, 0.42f, 0.22f),
        FLinearColor(1.0f, 0.96f, 0.86f),
        Daylight));
}
