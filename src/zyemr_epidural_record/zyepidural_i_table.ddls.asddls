@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Definition View of Epidural RCD Table'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZYEPIDURAL_I_TABLE
  as select from zyepidural_table
  association to parent ZYEPIDURAL_I_RCD as _main on  $projection.Zuuid = _main.Zuuid
                                                  and $projection.AdmId = _main.AdmId
{
  key zuuid           as Zuuid,
  key adm_id          as AdmId,
  key sid             as Sid,
      patient_id      as PatientId,
      ztime           as Ztime,
      infusion        as Infusion,
      bolus           as Bolus,
      level_lr        as LevelLr,
      bp              as Bp,
      puls            as Puls,
      fhr             as Fhr,
      comm            as Comm,
      zcreatedby      as Zcreatedby,
      zcreatedat      as Zcreatedat,
      zchangedby      as Zchangedby,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged,
      _main
}
