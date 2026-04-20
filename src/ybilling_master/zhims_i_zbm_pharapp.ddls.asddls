@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZBM_PHARAPP'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZBM_PHARAPP
  as select from zbm_pharapp
{
  key   material        as Material,
  key   payercat        as Payercat,
  key   payer           as Payer,
  key   location        as Location,
        payername       as Payername,
        rate            as Rate,
        approved        as Approved,
        fromdt          as Fromdt,
        todt            as Todt,
        @Semantics.user.createdBy: true
        zcreatedby      as Zcreatedby,
        @Semantics.systemDateTime.createdAt: true
        zcreatedat      as Zcreatedat,
        @Semantics.user.lastChangedBy: true
        zchngdby        as Zchngdby,
        @Semantics.systemDateTime.localInstanceLastChangedAt: true
        zlcllastchanged as Zlcllastchanged,
        @Semantics.systemDateTime.lastChangedAt: true
        zlastchanged    as Zlastchanged
}
