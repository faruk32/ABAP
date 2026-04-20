@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View Payer Table '
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define root view entity ZI_PAYER
  as select from zpayer_ty       as _payer
    inner join   ZC_Userlocation as uloc on uloc.user_cb       = $session.user
                                         and(
                                           (
                                             uloc.Loc          = _payer.plant
                                           )
                                           or

                                           (
                                             uloc.Loc          = ''
                                             and(

                                               _payer.plant    = 'KL01'
                                               or _payer.plant = 'SL01'
                                             )
                                           )
                                         )
  //     ************************************************************** 
{
  key _payer.payer,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key _payer.offcode,
      _payer.plant,
      _payer.area,
      _payer.desig,
      _payer.yadd,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      _payer.zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      _payer.zlastchanged
}
