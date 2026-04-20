@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pre Anaesthesia Drugs table'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_PRE_ANAE_DRUGS as select from zpre_anae_drugs
association to parent ZI_PRE_ANAESTHESIA as _main on $projection.Zuuid = _main.Zuuid
                                                and  $projection.AdmId = _main.AdmId
{
key zpre_anae_drugs.zuuid as Zuuid,
key zpre_anae_drugs.adm_id as AdmId,
key zpre_anae_drugs.rnum as Rnum,
zpre_anae_drugs.medication as Medication,
zpre_anae_drugs.dosage as Dosage,
zpre_anae_drugs.zcreatedby as Zcreatedby,
zpre_anae_drugs.zcreatedat as Zcreatedat,
zpre_anae_drugs.zchangedby as Zchangedby,
zpre_anae_drugs.zlcllastchanged as Zlcllastchanged,
zpre_anae_drugs.zlastchanged as Zlastchanged,
_main
}
