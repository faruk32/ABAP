@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basis view of Bill head hierarchy hd'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZI_BILLHEAD_HIERARCHY_HD
  as select from zbhead_hierar_hd
  //composition[*] of ZI_BILLHEAD_HIERARCHY_IT as _child
  //composition[*] of ZI_MAINTAIN_IPD_PACK as _main

{
  key matcode         as Matcode,
  key plant           as Plant,
  key bedty           as Bedty,
  key payercat        as Payercat,
  key payeruhid       as Payeruhid,
      payername       as Payername,
      @EndUserText.label: 'Material Description'
      matdes          as Matdes,
      @EndUserText.label: 'Material Detail Description'
      matdes_dtl      as matdes_dtl,
      @UI.hidden: true
      serid           as Serid,
      @UI.hidden: true
      cuky_field      as CukyField,
      @Semantics.amount.currencyCode :'CukyField'
      netprice        as Netprice,
      @UI.hidden: true
      nodays_stay     as Nodaysstay,
      @UI.hidden: true
      vfrom           as Vfrom,
      @UI.hidden: true
      vto             as Vto,
      department      as Department,

      @UI.hidden: true
      zlcllastchanged as Zlcllastchanged,
      @UI.hidden: true
      zlastchanged    as Zlastchanged
}
