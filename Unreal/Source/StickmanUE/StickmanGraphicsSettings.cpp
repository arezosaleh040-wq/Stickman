#include "StickmanGraphicsSettings.h"
#include "GameFramework/GameUserSettings.h"

void UStickmanGraphicsSettings::ApplyGraphicsPreset(int32 QualityLevel)
{
    if (UGameUserSettings* Settings = UGameUserSettings::GetGameUserSettings())
    {
        const int32 SafeQualityLevel = FMath::Clamp(QualityLevel, 0, 3);

        Settings->SetOverallScalabilityLevel(SafeQualityLevel);
        Settings->SetViewDistanceQuality(SafeQualityLevel);
        Settings->SetAntiAliasingQuality(SafeQualityLevel);
        Settings->SetShadowQuality(SafeQualityLevel);
        Settings->SetGlobalIlluminationQuality(SafeQualityLevel);
        Settings->SetReflectionQuality(SafeQualityLevel);
        Settings->SetPostProcessingQuality(SafeQualityLevel);
        Settings->SetTextureQuality(SafeQualityLevel);
        Settings->SetEffectsQuality(SafeQualityLevel);
        Settings->SetFoliageQuality(SafeQualityLevel);
        Settings->SetShadingQuality(SafeQualityLevel);

        Settings->ApplySettings(false);
        Settings->SaveSettings();
    }
}
