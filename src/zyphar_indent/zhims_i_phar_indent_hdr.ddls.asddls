@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of zphar_indent'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_PHAR_INDENT_HDR
  as select from zphar_indent        as _phar
  //  **************************************
  //  location wise fiteration added on 14.10.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = _phar.paitentid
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
  //  **************************************
  composition [*] of ZHIMS_I_PHAR_INDENT_ITM as _child
{
  key _phar.paitentid       as Paitentid,
  key _phar.indno           as Indno,
  key _phar.admid           as Admid,
      _phar.bedno,
      _phar.patname         as Patname,
      _phar.inddat          as Inddat,
      _phar.indtime         as Indtime,
      _phar.paycat          as Paycat,
      _phar.payeruhid,
      _phar.doctor          as Doctor,
      _phar.nurse           as Nurse,
      _phar.remarks         as Remarks,
      _phar.dept            as Dept,
      _phar.status          as Status,
      _phar.dat             as Dat,
      _phar.medrequired     as Medrequired,
      _phar.attachment      as Attachment,
      _phar.mimetype        as Mimetype,
      _phar.filename        as Filename,
      _phar.authcheck,
      @Semantics.user.createdBy: true
      _phar.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      _phar.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      _phar.zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      _phar.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      _phar.zlastchanged    as Zlastchanged,
      _child

}
