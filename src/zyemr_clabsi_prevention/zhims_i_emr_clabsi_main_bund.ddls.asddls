@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View For CLABSI Main Bundle'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_I_EMR_CLABSI_MAIN_BUND
  as select from zclbsi_prev_main
  association     to parent ZHIMS_I_EMR_CLABSI_PREVENT as _parent    on  $projection.zuuid       = _parent.zuuid
                                                                     and $projection.admissionid = _parent.admissionid
  association [1] to I_BusinessUserBasic               as _createdby on  $projection.zcreatedby = _createdby.UserID
{
  key zuuid,
  key admissionid,
  key itemno,
      maindate,
      mainshift,
      mainno_days,
      line_dressing,
      hand_hygine,
      scrab_thehub,
      pro_site,
      trans_dress,
      repla_dress,
      review_cath,
      //      @Semantics.user.createdBy: true
      _createdby.PersonFullName as sign_user,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      _parent
}
