@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for IPD Discharge'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_IPD_DISCHARGE
  as select from zipd_discharge
    as discharge                                                                                        
//  **************************************                                                       
//  location wise fiteration added on 19.09.2025                                                
//  **************************************                                                      
  inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = discharge.zpatientid            
  inner join   ZC_Userlocation     as uloc    on uloc.user_cb           = $session.user         
                                              and(                                              
                                                (                                               
                                                  uloc.Location         = pat_reg.zloc_detl     
                                                )                                               
                                                or(                                             
                                                  uloc.Location         = ''                    
                                                  and pat_reg.zloc_detl = 'KOLKATA'             
                                                  or pat_reg.zloc_detl  = 'SILIGURI'            
                                                )                                               
                                              )         
{
  key discharge.zadmissionid    as Zadmissionid,
  key discharge.zpatientid      as Zpatientid,
  key discharge.zdischargeid    as Zdischargeid,
      discharge.zpatientname    as Zpatientname,
      discharge.bedid           as BedId,
      discharge.admdt           as Admdt,
      discharge.zgender         as Zgender,
      discharge.zdischargedesc  as Zdischargedesc,
      discharge.zdate           as Zdate,
      discharge.ztime           as Ztime,
      discharge.zeffectdt       as Zeffectdt,
      discharge.zeffecttime     as Zeffecttime,
      @Semantics.user.createdBy: true
      discharge.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      discharge.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      discharge.zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      discharge.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      discharge.zlastchanged    as Zlastchanged
}
