@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for OPD Report Delivery'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_OPD_RDEL_SERVICE as projection on zhims_i_opd_rdel_service
{
    key OpdId,
    key Payer,
    key Slno,
    Payeruhid,
    So,
    Soitem,
    PatientId,
    SerPack,
    Sermatnr,
    Sermtart,
    BookDt,
    Zdelivered,
    Zdeltime,
    Refundstatus,
    Zllastchanged,
    Zlastchanged,
    /* Associations */
    _parent : redirected to parent ZHIMS_C_OPD_RDEL_HDR 
}where Refundstatus is initial
