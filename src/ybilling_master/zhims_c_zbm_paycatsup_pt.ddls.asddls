@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZBM_PAYCATSUP_PT'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZBM_PAYCATSUP_PT as projection on ZHIMS_I_ZBM_PAYCATSUP_PT
{
      
   
    key Payercat,
    key Payer,
    key Itemno,
    
      
    Pattern,
    Zday,
    Limit,
    Zcreatedby,
    Zcreatedat,
    Zchngdby,
    Zlcllastchanged,
    Zlastchanged,
    /* Associations */
    _header : redirected to parent ZHIMS_C_ZBM_PAYCATSUP
}
