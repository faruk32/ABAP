@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pre Anaesthesia Drugs Consumption view'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity ZC_PRE_ANAE_DRUGS
  as projection on ZI_PRE_ANAE_DRUGS
{
@UI.hidden: true
  key Zuuid,
@UI.hidden: true  
  key AdmId,
@UI.hidden: true
  key Rnum,
@EndUserText.label: 'Medication'
      Medication,
@EndUserText.label: 'Dosage'      
      Dosage,
      Zcreatedby,
      Zcreatedat,
      Zchangedby,
      Zlcllastchanged,
      Zlastchanged,

      /* Associations */
      _main : redirected to parent ZC_PRE_ANAESTHESIA
}
