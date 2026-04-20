@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'HIMS Patient Registration Log'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZHIMS_I_IPD_ADM_LOG
  as select from zpat_api_log
  association to parent ZHIMS_I_IPD_ADM as _parent on $projection.Patientid = _parent.patient_id
                                                   and $projection.Customerid = _parent.adm_id
{
  key       patientid       as Patientid,
  key       customerid      as Customerid,
  key       zdate           as Zdate,
  key       ztime           as Ztime,
            url             as Url,
            json            as Json,
            flag            as Flag,
            system_date     as SystemDate,
            system_time     as SystemTime,
            statuscode      as Statuscode,
            responsetext    as Responsetext,
            triggered       as triggered,
            zcreatedby      as Zcreatedby,
            zcreatedat      as Zcreatedat,
            zchngdby        as Zchngdby,
            zlcllastchanged as Zlcllastchanged,
            zlastchanged    as Zlastchanged,
            _parent
}
