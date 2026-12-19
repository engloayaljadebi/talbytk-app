<?php

declare(strict_types=1);

namespace App\OpenApi;

use Dedoc\Scramble\Support\Generator\OpenApi;
use Dedoc\Scramble\Support\Generator\Parameter;
use Dedoc\Scramble\Support\Generator\RequestBodyObject;
use Dedoc\Scramble\Support\Generator\Response;
use Dedoc\Scramble\Support\Generator\Schema;
use Dedoc\Scramble\Support\Generator\Types\ObjectType;
use LogicException;

/** Documentation only. The controller/service validations remain authoritative. */
final class ApplyAttendanceContracts
{
    private const CONTRACT = <<<'JSON'
{"schemas":{"AttendancePinRequest":{"type":"object","properties":{"pin":{"type":"string","pattern":"^[0-9]{4,8}$","writeOnly":true}},"required":["pin"],"additionalProperties":false},"AttendancePinVersion":{"type":"object","properties":{"pin_version":{"type":"integer","minimum":1}},"required":["pin_version"]},"AttendancePinMaterial":{"type":"object","properties":{"iterations":{"type":"integer","enum":[600000]},"salt":{"type":"string","description":"Base64 encoded 32-byte salt."},"verifier":{"type":"string","description":"Sensitive base64 encoded local verifier. Store securely; never log."},"schema":{"type":"integer","enum":[1]},"owner_user_id":{"type":"string","format":"uuid"},"business_id":{"type":"string","format":"uuid"},"membership_id":{"type":"string","format":"uuid"},"pin_version":{"type":"integer","minimum":1},"issued_at_ms":{"type":"integer","format":"int64"},"expires_at_ms":{"type":"integer","format":"int64"}},"required":["iterations","salt","verifier","schema","owner_user_id","business_id","membership_id","pin_version","issued_at_ms","expires_at_ms"]},"AttendanceScheduleCreateRequest":{"type":"object","properties":{"day_of_week":{"type":"integer","minimum":1,"maximum":7},"is_rest_day":{"type":"boolean"},"starts_at":{"type":["string","null"],"pattern":"^(?:[01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]$"},"ends_at":{"type":["string","null"],"pattern":"^(?:[01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]$"},"end_day_offset":{"type":"integer","enum":[0,1]},"effective_from":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}$"},"effective_to":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}$"}},"required":["day_of_week","is_rest_day","starts_at","ends_at","end_day_offset","effective_from"],"additionalProperties":false},"AttendanceScheduleReviseRequest":{"type":"object","properties":{"expected_version":{"type":"integer","minimum":1},"is_rest_day":{"type":"boolean"},"starts_at":{"type":["string","null"],"pattern":"^(?:[01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]$"},"ends_at":{"type":["string","null"],"pattern":"^(?:[01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]$"},"end_day_offset":{"type":"integer","enum":[0,1]},"effective_from":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}$"}},"required":["expected_version","is_rest_day","starts_at","ends_at","end_day_offset","effective_from"],"additionalProperties":false},"AttendanceLeaveCreateRequest":{"type":"object","properties":{"type":{"type":"string","enum":["annual","sick","unpaid","other"]},"starts_on":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}$"},"ends_on":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}$"},"reason":{"type":["string","null"],"maxLength":2000}},"required":["type","starts_on","ends_on"],"additionalProperties":false},"AttendanceLeaveCancelRequest":{"type":"object","properties":{"expected_version":{"type":"integer","minimum":1}},"required":["expected_version"],"additionalProperties":false},"AttendanceVersionedId":{"type":"object","properties":{"id":{"type":"string","format":"uuid"},"version":{"type":"integer","minimum":1}},"required":["id","version"]},"AttendanceScheduleRevision":{"type":"object","properties":{"id":{"type":"string","format":"uuid"},"version":{"type":"integer","enum":[1]},"previous_id":{"type":"string","format":"uuid"},"previous_version":{"type":"integer","minimum":1}},"required":["id","version","previous_id","previous_version"]},"AttendanceEventRequest":{"type":"object","properties":{"schema_version":{"type":"integer","enum":[1]},"idempotency_key":{"type":"string","pattern":"^attendance:(check_in|check_out):[0-9a-f-]{36}$"},"client_attendance_id":{"type":"string","format":"uuid"},"business_membership_id":{"type":"string","format":"uuid"},"business_location_id":{"type":"string","format":"uuid"},"timezone_at_event":{"type":"string"},"work_date":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}$"},"operation":{"type":"string","enum":["check_in","check_out"]},"reported_at":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}(?:\\.0{3}(?:0{3})?)?Z$"},"source":{"type":"string","enum":["kiosk"]},"requires_review":{"type":"boolean","description":"Must be true; false is not accepted by the attendance protocol."}},"required":["schema_version","idempotency_key","client_attendance_id","business_membership_id","business_location_id","timezone_at_event","work_date","operation","reported_at","source","requires_review"],"additionalProperties":false},"AttendanceEventReceipt":{"type":"object","properties":{"idempotency_key":{"type":"string","pattern":"^attendance:(check_in|check_out):[0-9a-f-]{36}$"},"client_attendance_id":{"type":"string","format":"uuid"},"operation":{"type":"string","enum":["check_in","check_out"]},"accepted_version":{"type":"integer","minimum":1},"accepted_at":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"server_attendance_id":{"type":"string","format":"uuid"},"replayed":{"type":"boolean"}},"required":["idempotency_key","client_attendance_id","operation","accepted_version","accepted_at","server_attendance_id","replayed"]},"AttendanceReviewRequest":{"type":"object","properties":{"event":{"type":"string","enum":["check_in","check_out"]},"decision":{"type":"string","enum":["approve","reject","correct"]},"expected_version":{"type":"integer","minimum":1},"reason":{"type":["string","null"],"minLength":1,"maxLength":500},"official_at":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"}},"required":["event","decision","expected_version"],"additionalProperties":false},"AttendanceReviewResult":{"type":"object","properties":{"server_attendance_id":{"type":"string","format":"uuid"},"version":{"type":"integer","minimum":1},"check_in_approval_status":{"type":"string","enum":["pending","approved","rejected"]},"check_out_approval_status":{"type":"string","enum":["pending","approved","rejected"]},"requires_review":{"type":"boolean"}},"required":["server_attendance_id","version","check_in_approval_status","check_out_approval_status","requires_review"]},"AttendanceSnapshotLocation":{"type":"object","properties":{"id":{"type":"string","format":"uuid"},"business_id":{"type":"string","format":"uuid"},"name":{"type":"string"},"timezone":{"type":"string"}},"required":["id","business_id","name","timezone"]},"AttendanceSnapshotMembership":{"type":"object","properties":{"business_membership_id":{"type":"string","format":"uuid"},"user_id":{"type":"string","format":"uuid"},"business_id":{"type":"string","format":"uuid"},"status":{"type":"string","enum":["active"]},"display_name":{"type":["string","null"]},"username":{"type":["string","null"]},"joined_at":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"attendance_pin_version":{"type":"integer","minimum":0},"pin_enrolled":{"type":"boolean"},"role_codes":{"type":"array","items":{"type":"string"}}},"required":["business_membership_id","user_id","business_id","status","joined_at","attendance_pin_version","pin_enrolled","role_codes"]},"AttendanceSnapshotSchedule":{"type":"object","properties":{"id":{"type":"string","format":"uuid"},"business_membership_id":{"type":"string","format":"uuid"},"business_location_id":{"type":"string","format":"uuid"},"day_of_week":{"type":"integer","minimum":1,"maximum":7},"is_rest_day":{"type":"boolean"},"starts_at":{"type":["string","null"],"pattern":"^(?:[01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]$"},"ends_at":{"type":["string","null"],"pattern":"^(?:[01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]$"},"end_day_offset":{"type":"integer","enum":[0,1]},"effective_from":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}$"},"effective_to":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}$"},"version":{"type":"integer","minimum":1},"created_at":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"updated_at":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"}},"required":["id","business_membership_id","business_location_id","day_of_week","is_rest_day","starts_at","ends_at","end_day_offset","effective_from","effective_to","version","created_at","updated_at"]},"AttendanceSnapshotLeave":{"type":"object","properties":{"id":{"type":"string","format":"uuid"},"business_membership_id":{"type":"string","format":"uuid"},"type":{"type":"string","enum":["annual","sick","unpaid","other"]},"starts_on":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}$"},"ends_on":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}$"},"reason":{"type":["string","null"]},"recorded_by_user_id":{"type":["string","null"],"format":"uuid"},"version":{"type":"integer","minimum":1},"created_at":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"updated_at":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"deleted_at":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"}},"required":["id","business_membership_id","type","starts_on","ends_on","reason","recorded_by_user_id","version","created_at","updated_at","deleted_at"]},"AttendanceSnapshot":{"type":"object","properties":{"schema_version":{"type":"integer","enum":[1]},"complete":{"type":"boolean","description":"Must be true; false is not accepted by the attendance protocol."},"business_id":{"type":"string","format":"uuid"},"owner_user_id":{"type":"string","format":"uuid"},"generated_at":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"actor_membership_id":{"type":"string","format":"uuid"},"expires_at":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"location":{"$ref":"#/components/schemas/AttendanceSnapshotLocation"},"memberships":{"type":"array","items":{"$ref":"#/components/schemas/AttendanceSnapshotMembership"}},"schedules":{"type":"array","items":{"$ref":"#/components/schemas/AttendanceSnapshotSchedule"}},"leaves":{"type":"array","items":{"$ref":"#/components/schemas/AttendanceSnapshotLeave"}}},"required":["schema_version","complete","business_id","owner_user_id","generated_at","actor_membership_id","expires_at","location","memberships","schedules","leaves"]},"AttendanceHistoryReceipt":{"type":"object","properties":{"idempotency_key":{"type":"string","pattern":"^attendance:(check_in|check_out):[0-9a-f-]{36}$"},"client_attendance_id":{"type":"string","format":"uuid"},"operation":{"type":"string","enum":["check_in","check_out"]},"accepted_version":{"type":"integer","minimum":1},"accepted_at":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"}},"required":["idempotency_key","client_attendance_id","operation","accepted_version","accepted_at"]},"AttendanceHistoryRecord":{"type":"object","properties":{"server_attendance_id":{"type":"string","format":"uuid"},"business_membership_id":{"type":"string","format":"uuid"},"business_location_id":{"type":"string","format":"uuid"},"work_date":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}$"},"timezone_at_event":{"type":["string","null"]},"check_in_at":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"check_in_reported_at":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"check_in_received_at":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"check_in_approved_at":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"check_in_source":{"type":"string","enum":["mobile","kiosk","manager","auto"]},"check_in_time_trusted":{"type":"boolean"},"check_in_approval_status":{"type":"string","enum":["pending","approved","rejected"]},"check_in_approved_by_user_id":{"type":["string","null"],"format":"uuid"},"check_in_approval_reason":{"type":["string","null"]},"check_out_at":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"check_out_reported_at":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"check_out_received_at":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"check_out_approved_at":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"check_out_source":{"type":["string","null"],"enum":["mobile","kiosk","manager","auto",null]},"check_out_time_trusted":{"type":"boolean"},"check_out_approval_status":{"type":"string","enum":["pending","approved","rejected"]},"check_out_approved_by_user_id":{"type":["string","null"],"format":"uuid"},"check_out_approval_reason":{"type":["string","null"]},"recorded_by_user_id":{"type":["string","null"],"format":"uuid"},"notes":{"type":["string","null"]},"corrected_by_user_id":{"type":["string","null"],"format":"uuid"},"correction_reason":{"type":["string","null"]},"corrected_at":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"requires_review":{"type":"boolean"},"version":{"type":"integer","minimum":1},"created_at":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"updated_at":{"type":["string","null"],"pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"receipts":{"type":"array","items":{"$ref":"#/components/schemas/AttendanceHistoryReceipt"}}},"required":["server_attendance_id","business_membership_id","business_location_id","work_date","timezone_at_event","check_in_at","check_in_reported_at","check_in_received_at","check_in_approved_at","check_in_source","check_in_time_trusted","check_in_approval_status","check_in_approved_by_user_id","check_in_approval_reason","check_out_at","check_out_reported_at","check_out_received_at","check_out_approved_at","check_out_source","check_out_time_trusted","check_out_approval_status","check_out_approved_by_user_id","check_out_approval_reason","recorded_by_user_id","notes","corrected_by_user_id","correction_reason","corrected_at","requires_review","version","created_at","updated_at","receipts"]},"AttendanceHistory":{"type":"object","properties":{"schema_version":{"type":"integer","enum":[1]},"complete":{"type":"boolean","description":"Must be true; false is not accepted by the attendance protocol."},"business_id":{"type":"string","format":"uuid"},"owner_user_id":{"type":"string","format":"uuid"},"generated_at":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"},"record_count":{"type":"integer","minimum":0,"maximum":5000},"records":{"type":"array","items":{"$ref":"#/components/schemas/AttendanceHistoryRecord"}},"from_work_date":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}$"},"to_work_date":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}$"}},"required":["schema_version","complete","business_id","owner_user_id","generated_at","record_count","records","from_work_date","to_work_date"]}},"operations":{"attendance.calendar.schedule.create":{"path":"/businesses/{business}/attendance/memberships/{membership}/schedules","method":"post","body":{"required":true,"content":{"application/json":{"schema":{"$ref":"#/components/schemas/AttendanceScheduleCreateRequest"}}}},"description":"Rest day requires null times and offset zero. Working shift requires both times.","status":"201","response":{"$ref":"#/components/schemas/AttendanceVersionedId"},"query":[]},"attendance.calendar.schedule.revise":{"path":"/businesses/{business}/attendance/memberships/{membership}/schedules/{schedule}/revise","method":"post","body":{"required":true,"content":{"application/json":{"schema":{"$ref":"#/components/schemas/AttendanceScheduleReviseRequest"}}}},"description":"Creates a new dated schedule and closes the previous version.","status":"201","response":{"$ref":"#/components/schemas/AttendanceScheduleRevision"},"query":[]},"attendance.calendar.leave.create":{"path":"/businesses/{business}/attendance/memberships/{membership}/leaves","method":"post","body":{"required":true,"content":{"application/json":{"schema":{"$ref":"#/components/schemas/AttendanceLeaveCreateRequest"}}}},"description":"","status":"201","response":{"$ref":"#/components/schemas/AttendanceVersionedId"},"query":[]},"attendance.calendar.leave.cancel":{"path":"/businesses/{business}/attendance/memberships/{membership}/leaves/{leave}/cancel","method":"post","body":{"required":true,"content":{"application/json":{"schema":{"$ref":"#/components/schemas/AttendanceLeaveCancelRequest"}}}},"description":"","status":"200","response":{"$ref":"#/components/schemas/AttendanceVersionedId"},"query":[]},"attendance.events.sync":{"path":"/businesses/{business}/attendance/events","method":"post","body":{"required":true,"content":{"application/json":{"schema":{"$ref":"#/components/schemas/AttendanceEventRequest"}}}},"description":"Key must match attendance:{operation}:{client_attendance_id}. Checkout requires accepted check-in. Offline time requires review.","status":"200","response":{"$ref":"#/components/schemas/AttendanceEventReceipt"},"query":[]},"attendance.events.review":{"path":"/businesses/{business}/attendance/records/{record}/review","method":"post","body":{"required":true,"content":{"application/json":{"schema":{"$ref":"#/components/schemas/AttendanceReviewRequest"}}}},"description":"Reject and correct require reason. Only correction accepts official_at, in UTC with whole seconds.","status":"200","response":{"$ref":"#/components/schemas/AttendanceReviewResult"},"query":[]},"attendance.pin.set":{"path":"/businesses/{business}/attendance/memberships/{membership}/pin","method":"put","body":{"required":true,"content":{"application/json":{"schema":{"$ref":"#/components/schemas/AttendancePinRequest"}}}},"description":"","status":"200","response":{"$ref":"#/components/schemas/AttendancePinVersion"},"query":[]},"attendance.pin.revoke":{"path":"/businesses/{business}/attendance/memberships/{membership}/pin","method":"delete","body":null,"description":"","status":"200","response":{"$ref":"#/components/schemas/AttendancePinVersion"},"query":[]},"attendance.pin.provision":{"path":"/businesses/{business}/attendance/memberships/{membership}/pin/provision","method":"post","body":{"required":true,"content":{"application/json":{"schema":{"$ref":"#/components/schemas/AttendancePinRequest"}}}},"description":"Sensitive response; do not log or cache.","status":"200","response":{"$ref":"#/components/schemas/AttendancePinMaterial"},"query":[]},"attendance.snapshot":{"path":"/businesses/{business}/attendance/snapshot","method":"get","body":null,"description":"Complete authoritative context for the current actor and business. Excludes PIN secrets.","status":"200","response":{"$ref":"#/components/schemas/AttendanceSnapshot"},"query":[]},"attendance.history":{"path":"/businesses/{business}/attendance/history","method":"get","body":null,"description":"Inclusive work dates, maximum 31 days and 5000 records.","status":"200","response":{"$ref":"#/components/schemas/AttendanceHistory"},"query":[{"name":"from_work_date","in":"query","required":true,"schema":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}$"}},{"name":"to_work_date","in":"query","required":true,"schema":{"type":"string","pattern":"^\\d{4}-\\d{2}-\\d{2}$"}}]}}}
JSON;

    public function __invoke(OpenApi $document): void
    {
        $manifest = json_decode(self::CONTRACT, true, 64, JSON_THROW_ON_ERROR);
        unset($manifest['schemas']['AttendanceEventRequest']['properties']['requires_review']);
        $manifest['schemas']['AttendanceEventRequest']['required'] = array_values(array_diff(
            $manifest['schemas']['AttendanceEventRequest']['required'],
            ['requires_review'],
        ));
        $manifest['schemas']['AttendanceHistoryReceipt']['properties']['server_event_id'] = [
            'type' => 'string',
            'format' => 'uuid',
        ];
        $manifest['schemas']['AttendanceHistoryReceipt']['properties']['sequence'] = [
            'type' => 'integer',
            'format' => 'int64',
            'minimum' => 1,
        ];
        $manifest['schemas']['AttendanceHistoryReceipt']['properties']['payload_sha256'] = [
            'type' => 'string',
            'pattern' => '^[0-9a-f]{64}$',
        ];
        $manifest['schemas']['AttendanceHistoryReceipt']['required'] = [
            ...$manifest['schemas']['AttendanceHistoryReceipt']['required'],
            'server_event_id',
            'sequence',
            'payload_sha256',
        ];
        $manifest['schemas']['AttendanceEventReceipt']['properties']['sequence'] = [
            'type' => 'integer',
            'format' => 'int64',
            'minimum' => 1,
        ];
        $manifest['schemas']['AttendanceEventReceipt']['properties']['payload_sha256'] = [
            'type' => 'string',
            'pattern' => '^[0-9a-f]{64}$',
        ];
        $manifest['schemas']['AttendanceEventReceipt']['properties']['server_event_id'] = [
            'type' => 'string',
            'format' => 'uuid',
        ];
        $manifest['schemas']['AttendanceEventReceipt']['properties']['server_attendance_id'] = [
            'type' => ['string', 'null'],
            'format' => 'uuid',
        ];
        $manifest['schemas']['AttendanceEventReceipt']['required'] = [
            ...$manifest['schemas']['AttendanceEventReceipt']['required'],
            'server_event_id',
            'sequence',
            'payload_sha256',
        ];
        $manifest['schemas']['AttendanceRestoreEvent'] = [
            'type' => 'object',
            'properties' => [
                'sequence' => ['type' => 'integer', 'format' => 'int64', 'minimum' => 1],
                'server_event_id' => ['type' => 'string', 'format' => 'uuid'],
                'idempotency_key' => ['type' => 'string'],
                'client_attendance_id' => ['type' => 'string', 'format' => 'uuid'],
                'business_membership_id' => ['type' => 'string', 'format' => 'uuid'],
                'business_location_id' => ['type' => 'string', 'format' => 'uuid'],
                'timezone_at_event' => ['type' => 'string'],
                'work_date' => ['type' => 'string', 'pattern' => '^\\d{4}-\\d{2}-\\d{2}$'],
                'operation' => ['type' => 'string', 'enum' => ['check_in', 'check_out']],
                'reported_at' => ['type' => 'string', 'pattern' => '^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$'],
                'source' => ['type' => 'string', 'enum' => ['kiosk']],
                'payload_sha256' => ['type' => 'string', 'pattern' => '^[0-9a-f]{64}$'],
                'accepted_version' => ['type' => 'integer', 'minimum' => 1],
                'accepted_at' => ['type' => 'string', 'pattern' => '^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$'],
                'server_attendance_id_at_accept' => ['type' => ['string', 'null'], 'format' => 'uuid'],
                'attendance_record_id' => ['type' => ['string', 'null'], 'format' => 'uuid'],
            ],
            'required' => [
                'sequence', 'server_event_id', 'idempotency_key', 'client_attendance_id',
                'business_membership_id', 'business_location_id', 'timezone_at_event',
                'work_date', 'operation', 'reported_at', 'source', 'payload_sha256',
                'accepted_version', 'accepted_at', 'server_attendance_id_at_accept',
                'attendance_record_id',
            ],
        ];
        $manifest['schemas']['AttendanceRestorePage'] = [
            'type' => 'object',
            'properties' => [
                'schema_version' => ['type' => 'integer', 'enum' => [1]],
                'complete' => ['type' => 'boolean'],
                'business_id' => ['type' => 'string', 'format' => 'uuid'],
                'owner_user_id' => ['type' => 'string', 'format' => 'uuid'],
                'generated_at' => ['type' => 'string', 'pattern' => '^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$'],
                'from_work_date' => ['type' => ['string', 'null'], 'pattern' => '^\\d{4}-\\d{2}-\\d{2}$'],
                'to_work_date' => ['type' => ['string', 'null'], 'pattern' => '^\\d{4}-\\d{2}-\\d{2}$'],
                'page_size' => ['type' => 'integer', 'minimum' => 1, 'maximum' => 100],
                'has_more' => ['type' => 'boolean'],
                'next_cursor' => ['type' => ['string', 'null']],
                'events' => ['type' => 'array', 'items' => ['$ref' => '#/components/schemas/AttendanceRestoreEvent']],
                'records' => ['type' => 'array', 'items' => ['$ref' => '#/components/schemas/AttendanceHistoryRecord']],
            ],
            'required' => [
                'schema_version', 'complete', 'business_id', 'owner_user_id',
                'generated_at', 'from_work_date', 'to_work_date', 'page_size',
                'has_more', 'next_cursor', 'events', 'records',
            ],
        ];
        $manifest['operations']['attendance.restore'] = [
            'path' => '/businesses/{business}/attendance/restore',
            'method' => 'get',
            'body' => null,
            'description' => 'Restore ordered attendance backup events and their current records. Cursor is signed, business-scoped, and bound to the optional inclusive date range.',
            'status' => '200',
            'response' => ['$ref' => '#/components/schemas/AttendanceRestorePage'],
            'query' => [
                ['name' => 'from_work_date', 'in' => 'query', 'required' => false, 'schema' => ['type' => 'string', 'pattern' => '^\\d{4}-\\d{2}-\\d{2}$']],
                ['name' => 'to_work_date', 'in' => 'query', 'required' => false, 'schema' => ['type' => 'string', 'pattern' => '^\\d{4}-\\d{2}-\\d{2}$']],
                ['name' => 'cursor', 'in' => 'query', 'required' => false, 'schema' => ['type' => 'string', 'maxLength' => 2048]],
            ],
        ];
        $seen = [];
        foreach ($document->paths as $path) {
            foreach ($path->operations as $method => $operation) {
                $id = $operation->operationId;
                if (! is_string($id) || ! str_starts_with($id, 'attendance.')) {
                    continue;
                }
                $definition = $manifest['operations'][$id] ?? null;
                if (! $definition || isset($seen[$id]) || '/'.ltrim($path->path, '/') !== $definition['path'] || strtolower($method) !== $definition['method']) {
                    throw new LogicException('Unexpected attendance operation in OpenAPI.');
                }
                $seen[$id] = true;
                foreach ($operation->parameters as $parameter) {
                    if ($parameter instanceof Parameter && $parameter->in === 'path') {
                        $parameter->setSchema(new AttendanceContractSchema(['type' => 'string', 'format' => 'uuid']));
                    }
                }
                foreach ($definition['query'] as $query) {
                    $operation->addParameters([Parameter::make($query['name'], 'query')->required($query['required'])->setSchema(new AttendanceContractSchema($query['schema']))]);
                }
                if ($definition['body'] !== null) {
                    $operation->addRequestBodyObject(RequestBodyObject::make()->required()->setContent('application/json', new AttendanceContractSchema($definition['body']['content']['application/json']['schema'])));
                } else {
                    $operation->requestBodyObject = null;
                }
                if ($definition['description'] !== '') {
                    $operation->description($definition['description']);
                }
                $responses = [];
                $success = false;
                foreach ($operation->responses ?? [] as $response) {
                    if ($response instanceof Response) {
                        $status = (string) $response->code;
                        if (in_array($status, ['200', '201', '202', '204'], true)) {
                            if ($status !== $definition['status']) {
                                continue;
                            }
                            $response->setContent('application/json', new AttendanceContractSchema($definition['response']));
                            if ($response->description === '') {
                                $response->setDescription('Successful attendance operation.');
                            }
                            $success = true;
                        }
                        if ($status === '429') {
                            continue;
                        }
                        if ($response->description === '') {
                            $response->setDescription('Attendance operation response.');
                        }
                    }
                    $responses[] = $response;
                }
                if (! $success) {
                    throw new LogicException('Missing inferred attendance success response.');
                }
                $responses[] = Response::make(429)->setDescription('Too many requests. Retry after the rate limit allows.');
                $operation->responses = $responses;
            }
        }
        if (count($seen) !== count($manifest['operations'])) {
            throw new LogicException('Attendance operation coverage changed.');
        }
        if (isset($document->components->schemas['OrderResponseComparisonItemResource'])) {
            // Scramble infers JsonObject for this nullable integer accessor.
            $schema = $document->components->schemas['OrderResponseComparisonItemResource']->toArray();
            $schema['properties']['remaining_quantity'] = ['type' => ['integer', 'null']];
            $document->components->schemas['OrderResponseComparisonItemResource'] = new AttendanceContractSchema($schema);
        }
        foreach ($manifest['schemas'] as $name => $schema) {
            if (array_key_exists($name, $document->components->schemas)) {
                throw new LogicException('Attendance schema name collision.');
            }
            // Public schema registry, as used by the installed commercial transformer.
            $document->components->schemas[$name] = new AttendanceContractSchema($schema);
        }
    }
}

/** Preserve JSON Schema 2020-12 keywords exactly, including required nullable fields. */
final class AttendanceContractSchema extends Schema
{
    public function __construct(private readonly array $definition)
    {
        $this->type = new ObjectType;
    }

    public function toArray(): array
    {
        return $this->definition;
    }
}
