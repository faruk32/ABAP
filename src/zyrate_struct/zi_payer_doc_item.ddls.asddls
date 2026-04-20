@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'basic view for Doctor Payer rate'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_PAYER_DOC_ITEM
  as select from zdoc_payer_rate
  association to parent ZI_PAYER_RATE_HD as _parent on  $projection.Payer = _parent.payer
                                                    and $projection.Uhid  = _parent.uhid
{
  key    payer           as Payer,
  key    uhid            as Uhid,
  key    dept            as Dept,
  key    docid           as Docid,
  key    slno            as Slno,
         location,
         docname         as Docname,
         deptname        as Deptname,
         subdivision     as Subdivision,
         matnr           as Matnr,
         matdesc         as Matdesc,
         matgrp          as Matgrp,
         cuky_field      as CukyField,
         @Semantics.amount.currencyCode: 'CukyField'
         rate            as Rate,
         @Semantics.amount.currencyCode: 'CukyField'
         icurate         as Icurate,
         @Semantics.amount.currencyCode: 'CukyField'
         exerate         as Exerate,
         @Semantics.amount.currencyCode: 'CukyField'
         dourate         as Dourate,
         @Semantics.amount.currencyCode: 'CukyField'
         sinrate         as Sinrate,
         @Semantics.amount.currencyCode: 'CukyField'
         suirate         as Suirate,
         @Semantics.amount.currencyCode: 'CukyField'
         isorate         as Isorate,
         @Semantics.amount.currencyCode: 'CukyField'
         outrate         as Outrate,
         @Semantics.amount.currencyCode: 'CukyField'
         geisorate,
         @Semantics.amount.currencyCode: 'CukyField'
         pvtisorate,
         @Semantics.amount.currencyCode: 'CukyField'
         nursrate,
         @Semantics.amount.currencyCode: 'CukyField'
         paedwrdrate,
         @Semantics.amount.currencyCode: 'CukyField'
         picurate,
         @Semantics.amount.currencyCode: 'CukyField'
         nicurate,
         @Semantics.amount.currencyCode: 'CukyField'
         iculrate,
         @Semantics.amount.currencyCode: 'CukyField'
         burnrate,
         gedis           as Gedis,
         icudis          as Icudis,
         exedis          as Exedis,
         doudis          as Doudis,
         sindis          as Sindis,
         suidis          as Suidis,
         isodis          as Isodis,
         outdis          as Outdis,
         geisodis,
         pvtisodis,
         nursdis,
         paedwrddis,
         picudis,
         nicurdis,
         iculdis,
         burndis,
         validfo,
         validto,
         @Semantics.user.createdBy: true
         zcreatedby      as Zcreatedby,
         @Semantics.systemDateTime.createdAt: true
         zcreatedat      as Zcreatedat,
         @Semantics.user.lastChangedBy: true
         zchngdby        as Zchngdby,
         @Semantics.systemDateTime.localInstanceLastChangedAt: true
         zlcllastchanged as Zlcllastchanged,
         @Semantics.systemDateTime.lastChangedAt: true
         zlastchanged    as Zlastchanged,
         _parent
}
