@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface view for medication'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zhims_i_presc_antenal_m 
as select from zpresc_anten_med 
association to parent ZHIMS_I_PRESC_ANTENAL as _antenal on $projection.OpdBill = _antenal.OpdBill
                                            and   $projection.Zuid = _antenal.Zuid

{ 
    key zuid as Zuid,
    key opd_bill as OpdBill,
    key slno as Slno,
    predata  as predata,
    medcinname as Medcinname,
    route as Route,
    dosage as Dosage,
    value as Value,
    duration as Duration,
    zwhen as Zwhen,
    note as Note,
    zcreatedby as Zcreatedby,
    zcreatedat as Zcreatedat,
    zchngdby as Zchngdby,
    zlcllastchanged as Zlcllastchanged,
    zlastchanged as Zlastchanged,
    _antenal
}
