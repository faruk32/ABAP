@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Cardiology Medicine'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZOPD_I_CARDIO_MEDICINE
  as select from zopd_cardio_med
  association to parent ZOPD_I_CARDIOLOGY as _medi on  $projection.zuuid   = _medi.Zuuid
                                                   and $projection.Opdbill = _medi.OpdBill
{
  key zuuid,           
  key opd_bill as Opdbill,        
  key slno, 
      predata             as predata,           
      medcinname,  
      productstatus,    
      route,           
      dosage,          
      value ,          
      duration,        
      zwhen,           
      note,            
     @Semantics.user.createdBy: true
    zcreatedby,
    @Semantics.systemDateTime.createdAt: true
    zcreatedat,
    @Semantics.user.lastChangedBy: true
    zchngdby,
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    zlcllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    zlastchanged,   
      _medi // Make association public
}
