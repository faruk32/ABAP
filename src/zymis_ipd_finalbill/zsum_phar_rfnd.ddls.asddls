@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sum of Phar rfnd for fbill split3'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSUM_PHAR_RFND
  as select from ZHIMS_I_ZBM_PHARAPP
{
  key Material,
  key Payercat,
      Rate,
      Payer,
      Approved
}
where
  Approved = 'NO'
