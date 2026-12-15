# Laravel Coding Interview Practice — 3–5 and 5–6 years

| Level | Meaning | Time to give |
|---|---|---|
| 🔴 Must know | Live coding (5–15 min) | ~60% |
| 🟡 Often asked | Advanced coding (15–30 min) | ~30% |
| ⚪ Rare / additional | Specialized or machine coding (45–90 min for assignments) | ~10% |

Prefer Laravel built-in helpers, Eloquent and middleware over custom implementations. Keep each solution short without removing validation or authorization. Finish Must know first. Priorities are study recommendations, not measured interview frequencies.

Target Laravel 12, PHP 8.2+. Start with `composer create-project laravel/laravel practice "^12.0"`, configure database in .env, run `php artisan install:api`, `php artisan migrate`, and `php artisan serve`. Add `use Laravel\Sanctum\HasApiTokens;` to the User model imports and `use HasApiTokens;` inside the class for token exercises. Each route example replaces routes/api.php independently unless otherwise stated. For API requests send Accept: application/json; JSON bodies also need Content-Type: application/json. Use localhost:8000. Public read endpoints are local practice examples; apply access control for real user data. Create a user using the registration exercise before login, then retain its token for protected exercises. Laravel supplies application bootstrap; do not paste framework bootstrap into each route file.

---

# 🔴 MUST KNOW — 3–5 years

##### 1. Create a GET API with route and query parameters

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
use Illuminate\Http\Request;
Route::get('/users/{id}', function(Request $request, int $id) {
    return ['id' => $id, 'search' => $request->query('search', '')];
})->whereNumber('id');
```

routes/api.php. GET /api/users/42?search=phone → {"id":42,"search":"phone"}.

##### 2. Create a POST API with validation

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
use Illuminate\Http\Request;
Route::post('/users', function(Request $request) {
    $data=$request->validate(['name'=>'required|string|max:100','email'=>'required|email']);
    return response()->json($data,201);
});
```

POST /api/users with name and email. Invalid input returns 422 with Accept: application/json. Demo does not persist data.

##### 3. Fetch a user by ID using Eloquent

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
use App\Models\User;
Route::get('/users/{id}', fn(int $id) => User::findOrFail($id)->only(['id','name','email']))->whereNumber('id');
```

GET /api/users/1. Returns 404 if absent.

##### 4. Create a user with password hashing

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
use Illuminate\Http\Request;
use App\Models\User;
Route::post('/users', function(Request $r) {
    $d=$r->validate(['name'=>'required|string|max:100','email'=>'required|email|unique:users,email','password'=>'required|string|min:12']);
    $u = User::create($d); // Default User model has a hashed password cast.
    return response()->json($u->only(['id','name','email']),201);
});
```

POST /api/users with name, email and password. Default users migration and User model with the hashed password cast required.

##### 5. Update a user using PATCH

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
use Illuminate\Http\Request;
Route::patch('/me', function(Request $r) {
    $r->user()->update($r->validate(['name'=>'required|string|max:100']));
    return $r->user()->only(['id','name','email']);
})->middleware('auth:sanctum');
```

PATCH /api/me with bearer token and {"name":"New Name"}. Requires Sanctum setup below.

##### 6. Delete the authenticated user

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
use Illuminate\Http\Request;
Route::delete('/me', function(Request $r) { $r->user()->delete(); return response()->noContent(); })->middleware('auth:sanctum');
```

DELETE /api/me with bearer token. Returns 204. Production should consider reauthentication and token cleanup.

##### 7. Implement pagination

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
use App\Models\User;
Route::get('/users', fn()=>User::select('id','name')->orderBy('id')->paginate(10));
```

GET /api/users?page=2. Returns data and pagination metadata. Demo exposes names; restrict access as appropriate.

##### 8. Implement searching and safe sorting

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
use Illuminate\Http\Request;
use App\Models\User;
Route::get('/users', function(Request $r) {
    $d=$r->validate(['search'=>'nullable|string|max:100','sort'=>'nullable|in:name,id','direction'=>'nullable|in:asc,desc']);
    return User::select('id','name')->when(isset($d['search']), fn($q) => $q->where('name', 'like', '%'.$d['search'].'%'))->orderBy($d['sort']??'id',$d['direction']??'asc')->paginate(10);
});
```

GET /api/users?search=Sam&sort=name&direction=asc. Sort columns are allowlisted.

##### 9. Create custom middleware to validate an API key

**ANS :**

```php
<?php
namespace App\Http\Middleware;
use Illuminate\Http\Request;
use Closure;
use Symfony\Component\HttpFoundation\Response;
class CheckApiKey {
    public function handle(Request $r, Closure $next): Response {
        $key=config('services.demo.key');
        abort_unless(is_string($key) && $key!=='' && hash_equals($key,(string)$r->header('X-API-Key')),401);
        return $next($r);
    }
}
```

Save as app/Http/Middleware/CheckApiKey.php. In config/services.php add `'demo' => ['key' => env('DEMO_API_KEY')]` to the returned array. Set DEMO_API_KEY in .env. In routes/api.php: `Route::get('/private', fn()=>['ok'=>true])->middleware(\App\Http\Middleware\CheckApiKey::class);` with Route facade import. Test with X-API-Key header.

##### 10. Create a login API that issues a Sanctum token

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use App\Models\User;
Route::post('/login', function(Request $r) {
    $d=$r->validate(['email'=>'required|email','password'=>'required|string']);
    $u=User::where('email',$d['email'])->first();
    if (!$u || !Hash::check($d['password'],$u->password)) return response()->json(['message'=>'Invalid credentials'],401);
    return ['token'=>$u->createToken('api')->plainTextToken];
})->middleware('throttle:5,1');
```

POST /api/login with existing user credentials. Requires Sanctum and HasApiTokens trait. Sanctum tokens are not JWTs.

##### 11. Create a protected API route

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
use Illuminate\Http\Request;
Route::get('/me',fn(Request $r)=>$r->user()->only(['id','name','email']))->middleware('auth:sanctum');
```

GET /api/me with Authorization: Bearer TOKEN. Without token: 401.

##### 12. Implement logout by revoking the current token

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
use Illuminate\Http\Request;
Route::post('/logout',function(Request $r){ $r->user()->currentAccessToken()->delete(); return response()->noContent(); })->middleware('auth:sanctum');
```

POST /api/logout with a personal access bearer token; not intended for cookie-based SPA sessions.

##### 13. Implement rate limiting for an API

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
Route::get('/ping',fn()=>['ok'=>true])->middleware('throttle:5,1');
```

GET /api/ping repeatedly. More than five requests per minute for the same throttle key returns 429.

##### 14. Prevent SQL injection with parameter binding

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
Route::get('/lookup',function(Request $r){
    $r->validate(['id'=>'required|integer|min:1']);
    return DB::table('users')->select('id','name')->where('id', $r->integer('id'))->get();
});
```

GET /api/lookup?id=1. The query builder automatically binds the ID; no raw SQL is needed.

---

# 🟡 OFTEN ASKED — 5–6 years

##### 15. Cache an API response and invalidate it on update

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Cache;
use Illuminate\Http\Request;
use App\Models\User;
Route::get('/me',function(Request $r){$id=$r->user()->id; return Cache::remember("user:$id",60,fn()=>User::findOrFail($id)->only(['id','name']));})->middleware('auth:sanctum');
Route::patch('/me',function(Request $r){$d=$r->validate(['name'=>'required|string|max:100']);$r->user()->update($d);Cache::forget('user:'.$r->user()->id);return $r->user()->only(['id','name']);})->middleware('auth:sanctum');
```

GET then PATCH /api/me. Basic cache-aside example; concurrent reads can require stronger invalidation coordination.

##### 16. Prevent overselling with an atomic stock update

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\DB;
Route::post('/products/{id}/buy',function(int $id){
    $changed=DB::table('products')->where('id',$id)->where('stock','>',0)->decrement('stock');
    return $changed ? response()->json(['message'=>'Reserved']) : response()->json(['message'=>'Unavailable'],409);
})->whereNumber('id');
```

Create products table with integer id and nonnegative integer stock; insert id=1, stock=1. Two requests: one succeeds, one returns 409. This only reserves stock, not payment.

##### 17. Call an external API with timeout and retry

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Http;
Route::get('/external',function(){
    try { return Http::timeout(3)->retry(2,100)->get('https://jsonplaceholder.typicode.com/todos/1')->throw()->json(); }
    catch (\Illuminate\Http\Client\RequestException|\Illuminate\Http\Client\ConnectionException $e) { return response()->json(['message'=>'Upstream unavailable'],502); }
});
```

GET /api/external. Requires internet access. GET is safe to retry; avoid blindly retrying non-idempotent writes.

##### 18. Upload a validated file to private storage

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
use Illuminate\Http\Request;
Route::post('/upload',function(Request $r){
    $r->validate(['file'=>'required|file|mimes:pdf|max:2048']);
    return response()->json(['path'=>$r->file('file')->store('documents','local')],201);
})->middleware('auth:sanctum');
```

POST multipart/form-data with file and bearer token. PDF up to 2 MB. Production may require malware scanning.

##### 19. Write a feature test for validation

**ANS :**

```php
<?php
namespace Tests\Feature;
use Tests\TestCase;
use Illuminate\Support\Facades\Route;
use Illuminate\Http\Request;
class ValidationTest extends TestCase {
    public function test_invalid_email_returns_422(): void {
        Route::post('/test-email',function(Request $r){return $r->validate(['email'=>'required|email']);});
        $this->postJson('/test-email',['email'=>'bad'])->assertUnprocessable()->assertJsonValidationErrors('email');
    }
}
```

Save as tests/Feature/ValidationTest.php. Run `php artisan test --filter=ValidationTest`.

##### 20. Create a queued background job

**ANS :**

```php
<?php
namespace App\Jobs;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use Illuminate\Support\Facades\Log;
class ProcessReport implements ShouldQueue {
    use Queueable;
    public int $tries=3;
    public function __construct(public int $reportId) {}
    public function handle(): void { Log::info('Processing report',['id'=>$this->reportId]); }
}
```

Save as app/Jobs/ProcessReport.php. Set QUEUE_CONNECTION=database, migrate default jobs table, run `php artisan queue:work`. Dispatch using `\App\Jobs\ProcessReport::dispatch(42);` in `php artisan tinker`. Demo logs rather than generates a report.

---

# ⚪ RARE / ADDITIONAL — 5–6 years

##### 21. Implement a small task CRUD API (machine coding)

**ANS :**

```php
<?php
use Illuminate\Support\Facades\Route;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
Route::middleware('auth:sanctum')->group(function(){
    Route::get('/tasks',fn(Request $r)=>DB::table('tasks')->where('user_id',$r->user()->id)->orderBy('id')->paginate(10));
    Route::post('/tasks',function(Request $r){$d=$r->validate(['title'=>'required|string|max:200']);$id=DB::table('tasks')->insertGetId(['title'=>$d['title'],'user_id'=>$r->user()->id]);return response()->json(['id'=>$id],201);});
    Route::get('/tasks/{id}',function(Request $r,int $id){$t=DB::table('tasks')->where('user_id',$r->user()->id)->where('id',$id)->first();abort_unless($t,404);return response()->json($t);});
    Route::patch('/tasks/{id}',function(Request $r,int $id){$d=$r->validate(['title'=>'required|string|max:200']);$q=DB::table('tasks')->where('user_id',$r->user()->id)->where('id',$id);abort_unless($q->exists(),404);$q->update($d);return response()->noContent();});
    Route::delete('/tasks/{id}',function(Request $r,int $id){abort_unless(DB::table('tasks')->where('user_id',$r->user()->id)->where('id',$id)->delete(),404);return response()->noContent();});
});
```

Create tasks table via migration: `$table->id(); $table->foreignId('user_id')->constrained()->cascadeOnDelete(); $table->string('title',200);` inside Schema::create. Use bearer token. Test POST, GET, PATCH and DELETE /api/tasks (item routes use ID).
