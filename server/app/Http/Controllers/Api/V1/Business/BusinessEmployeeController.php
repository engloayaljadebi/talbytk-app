<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1\Business;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Business\StoreBusinessEmployeeRequest;
use App\Http\Resources\Api\V1\BusinessEmployeeResource;
use App\Services\Business\BusinessEmployeeService;
use Illuminate\Http\JsonResponse;

final class BusinessEmployeeController extends Controller
{
    public function __construct(
        private readonly BusinessEmployeeService $employeeService,
    ) {}

    /**
     * إضافة موظف جديد وربطه بالنشاط مباشرة.
     *
     * يملك المالك إضافة مدير أو موظف، بينما يملك المدير إضافة موظف فقط.
     */
    public function store(
        StoreBusinessEmployeeRequest $request,
        string $business,
    ): JsonResponse {
        $membership = $this->employeeService->create(
            $request->user(),
            $business,
            $request->validated(),
        );

        return (new BusinessEmployeeResource($membership))
            ->response()
            ->setStatusCode(201);
    }
}
