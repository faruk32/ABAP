@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZEMR_TREAT_SHEET'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZEMR_TREAT_SHEET
  as select from zemr_treat_sheet
  //association [1..1] to ZHIMS_I_ZEMR_INTL_TREAT as _IntlTreat on $projection.Patientid = _IntlTreat.Patientid
  //                                                           and $projection.Episodeid = _IntlTreat.Episodeid
  composition [1..1] of ZHIMS_I_ZEMR_INTL_TREAT_READ as _INTIAL_TREAT
{
  key episodeid       as Episodeid,
  key patientid       as Patientid,
      zfname          as Zfname,
      zmname          as Zmname,
      zlname          as Zlname,
      age             as Age,
      gender          as Gender,
      bedno           as Bedno,
      condoc          as Condoc,
      zdate           as Zdate,
      ztime           as Ztime,
      pronote         as Pronote,
      //    _IntlTreat.BedSorePrev as      BedSorePrev,
      //    _IntlTreat.UlcerProphy as      UlcerProphy,
      //    _IntlTreat.DvtProphy as        DvtProphy,
      //    _IntlTreat.InfecCont as        InfecCont,
      //    _IntlTreat.BowelBladder as     BowelBladder,
      //    _IntlTreat.ProvDiagnosis as    ProvDiagnosis,
      //    _IntlTreat.IntlInves as        IntlInves,
      //    _IntlTreat.NutritonPlan as     NutritonPlan,
      //    _IntlTreat.PlanCare as         PlanCare,
      //    _IntlTreat.RcntOpdInv as       RcntOpdInv,
      attachment,
      mimetype,
      filename,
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

      //    _IntlTreat
      _INTIAL_TREAT
}
