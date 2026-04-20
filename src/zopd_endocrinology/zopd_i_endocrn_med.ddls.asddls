@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for ENDOCRINOLOGY MEDICATION'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZOPD_I_ENDOCRN_MED as select from zendocrino_med
association to parent ZOPD_I_ENDOCRINOLOGY as _presc on $projection.Zuuid   =  _presc.Zuuid
                                                   and $projection.OpdBill = _presc.OpdBill

{

    @ObjectModel.foreignKey.association: '_presc'
    key zuuid as Zuuid,
    @ObjectModel.foreignKey.association: '_presc' 
    key opd_bill as OpdBill,
    key slno as Slno,
    prev_data as prev_data,
    medcinname as Medcinname,
    route as Route,
    dosage as Dosage,
    value as Value,
    duration as Duration,
    zwhen as Zwhen,
    note as Note,
    @Semantics.user.createdBy: true
    zcreatedby      as Zcreatedby,
    @Semantics.systemDateTime.createdAt: true
    zcreatedat      as Zcreatedat,
    @Semantics.user.localInstanceLastChangedBy: true
    zchngdby        as zchngdby,
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    zlcllastchanged as Zlcllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    zlastchanged    as Zlastchanged,
    _presc
 }
