@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for Discharge Log'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZIPD_I_DISCHARGE_LOG
  as select from zipd_dischrg_log
  //  composition of target_data_source_name as _association_name
{
  key logid              as Logid,
  key zadmissionid       as Zadmissionid,
  key zpatientid         as Zpatientid,
  key zdischargeid       as Zdischargeid,
      zpatientname       as Zpatientname,
      bedid              as Bedid,
      admdt              as Admdt,
      zgender            as Zgender,
      zdischargedesc     as Zdischargedesc,
      zdate              as Zdate,
      ztime              as Ztime,
      zeffectdt          as Zeffectdt,
      zeffecttime        as Zeffecttime,
      zcreatedby         as Zcreatedby,
      zcreatedat         as Zcreatedat,
      zchngdby           as Zchngdby,
      zchangedby         as Zchangedby,
      zchangeat          as Zchangeat,
      changing_operation as ChangingOperation,
      zlcllastchanged    as Zlcllastchanged,
      zlastchanged       as Zlastchanged
      //      _association_name // Make association public
}
