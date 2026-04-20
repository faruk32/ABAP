@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD receipt with refund'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

@Metadata.allowExtensions: true
define view entity ZMIS_PACKAGE_DETAILS
  as select from ZTF_PACKAGE_DETAILS
{
  key   pack_matnr,
  key   pack_name,
  key   pack_type,
        pack_dept,
        @Semantics.amount.currencyCode : 'cuky'
        pack_val,
        pack_dur,
        CUKY
}
