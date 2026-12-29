<?php

declare(strict_types=1);

namespace EvoStream\Tests;

final class AccountsTest extends ServerTestCase
{
    public function testLoginGivesTheUser(): void
    {
        $login = $this->ok('POST', 'login', self::credentials('edzo'));
        self::assertSame('coach', $login['user']['role']);
        self::assertSame('Edző Éva', $login['user']['name']);
        self::assertSame($login['user'], $this->ok('GET', 'me', token: $login['token'])['user']);
    }

    public function testWrongLogins(): void
    {
        $this->assertFails(401, 'wrong_credentials', 'POST', 'login', self::credentials('edzo', 'mas-jelszo'));
        $this->assertFails(401, 'wrong_credentials', 'POST', 'login', self::credentials('edzo', 'x'));
        $this->assertFails(401, 'wrong_credentials', 'POST', 'login', self::credentials('senki'));
        $this->assertFails(401, 'unauthorized', 'GET', 'me');
        $this->assertFails(401, 'unauthorized', 'GET', 'me', token: str_repeat('0', 64));
    }

    public function testTooManyAttemptsOnAUsername(): void
    {
        for ($i = 0; $i < 10; $i++) {
            $this->ip = "10.0.1.$i";
            $this->assertFails(401, 'wrong_credentials', 'POST', 'login', self::credentials('edzo', 'mas-jelszo'));
        }
        $this->assertFails(429, 'too_many_attempts', 'POST', 'login', self::credentials('edzo'));
        // Those logged in can work on.
        $this->ok('GET', 'me', token: $this->coach);

        $this->db->run('UPDATE {attempts} SET at = at - 15 * 60 * 1000');
        $this->ok('POST', 'login', self::credentials('edzo'));
    }

    public function testTooManyAttemptsFromAnAddress(): void
    {
        for ($i = 0; $i < 30; $i++) {
            $this->assertFails(403, 'wrong_code', 'POST', 'join', ['code' => "AAAAA-$i"] + self::credentials('valaki'));
        }
        $this->assertFails(429, 'too_many_attempts', 'POST', 'login', self::credentials('edzo'));
        $this->ip = '10.0.0.2';
        $this->ok('POST', 'login', self::credentials('edzo'));
    }

    public function testLoginsThatSucceedAreNotLimited(): void
    {
        for ($i = 0; $i < 12; $i++) {
            $this->ok('POST', 'login', self::credentials('edzo'));
        }
        self::assertSame(0, $this->db->value('SELECT COUNT(*) FROM {attempts}'));
    }

    public function testInviteMakesAnAthlete(): void
    {
        $anna = $this->addAthlete('Anna');
        $code = $this->invite($anna);
        self::assertMatchesRegularExpression('/^[0-9A-Z]{5}-[0-9A-Z]{5}$/', $code);
        self::assertSame($anna, $this->ok('GET', 'invites', token: $this->coach)['invites'][0]['profileId']);

        $typed = strtolower(strtr($code, ['-' => ' ', '0' => 'O']));
        $join = $this->ok('POST', 'join', ['code' => $typed] + self::credentials('Ánna'));
        self::assertSame('athlete', $join['user']['role']);
        self::assertSame($anna, $join['user']['profileId']);
        self::assertSame([], $this->ok('GET', 'invites', token: $this->coach)['invites']);

        $this->assertFails(403, 'wrong_code', 'POST', 'join', ['code' => $code] + self::credentials('masik'));
        $this->ok('POST', 'login', self::credentials('ánna'));
    }

    public function testExpiredAndReplacedCodes(): void
    {
        $anna = $this->addAthlete('Anna');
        $old = $this->invite($anna);
        $new = $this->invite($anna);
        $this->assertFails(403, 'wrong_code', 'POST', 'join', ['code' => $old] + self::credentials('anna'));
        $this->db->run('UPDATE {invites} SET expires_at = ?', [\EvoStream\now() - 1]);
        $this->assertFails(403, 'wrong_code', 'POST', 'join', ['code' => $new] + self::credentials('anna'));
    }

    public function testTakenUsernameLeavesTheCodeUsable(): void
    {
        $code = $this->invite($this->addAthlete('Anna'));
        $this->assertFails(409, 'username_taken', 'POST', 'join', ['code' => $code] + self::credentials('EDZO'));
        $this->ok('POST', 'join', ['code' => $code] + self::credentials('anna'));
    }

    public function testNewCodeResetsAForgottenPassword(): void
    {
        $anna = $this->addAthlete('Anna');
        $old = $this->joinAs('anna', $anna);
        $code = $this->invite($anna);
        $this->ok('POST', 'join', ['code' => $code] + self::credentials('anna', 'uj-jelszo-1'));

        $this->assertFails(401, 'unauthorized', 'GET', 'me', token: $old);
        $this->assertFails(401, 'wrong_credentials', 'POST', 'login', self::credentials('anna'));
        $this->ok('POST', 'login', self::credentials('anna', 'uj-jelszo-1'));
        self::assertSame(2, $this->db->value('SELECT COUNT(*) FROM {users}'));
    }

    public function testNewAccountsNeedAProperNameAndPassword(): void
    {
        $code = ['code' => $this->invite($this->addAthlete('Anna'))];
        $this->assertFails(422, 'invalid_username', 'POST', 'join', $code + self::credentials('a b c'));
        $this->assertFails(422, 'invalid_username', 'POST', 'join', $code + self::credentials('ab'));
        $this->assertFails(422, 'invalid_password', 'POST', 'join', $code + self::credentials('anna', 'rovid'));
        $this->assertFails(422, 'invalid_password', 'POST', 'join', $code + self::credentials('anna', str_repeat('a', 73)));
    }

    public function testOnlyACoachCanInviteAndMigrate(): void
    {
        $anna = $this->addAthlete('Anna');
        $token = $this->joinAs('anna', $anna);
        $this->assertFails(403, 'forbidden', 'GET', 'invites', token: $token);
        $this->assertFails(403, 'forbidden', 'POST', 'invites', ['role' => 'coach', 'profileId' => $anna], $token);
        $this->assertFails(403, 'forbidden', 'POST', 'migrate', token: $token);
        $this->assertFails(403, 'forbidden', 'POST', 'sync/push', ['records' => []], $token);
        $this->assertFails(404, 'unknown_profile', 'POST', 'invites', ['role' => 'coach', 'profileId' => $anna], $this->coach);
    }

    public function testLogoutAndTokensLeftUnused(): void
    {
        $token = $this->ok('POST', 'login', self::credentials('edzo'))['token'];
        $this->ok('POST', 'logout', token: $token);
        $this->assertFails(401, 'unauthorized', 'GET', 'me', token: $token);
        $this->ok('GET', 'me', token: $this->coach);

        $this->db->run('UPDATE {tokens} SET used_at = used_at - ?', [181 * 24 * 60 * 60 * 1000]);
        $this->assertFails(401, 'unauthorized', 'GET', 'me', token: $this->coach);
    }

    public function testDevices(): void
    {
        $anna = $this->joinAs('anna', $this->addAthlete('Anna'));
        $bence = $this->joinAs('bence', $this->addAthlete('Bence'));

        $all = $this->ok('GET', 'devices', token: $this->coach)['accounts'];
        self::assertSame(['edzo', 'anna', 'bence'], array_column($all, 'username'));
        self::assertTrue($all[0]['devices'][0]['current']);
        self::assertFalse($all[1]['devices'][0]['current']);
        $own = $this->ok('GET', 'devices', token: $anna)['accounts'];
        self::assertSame(['anna'], array_column($own, 'username'));

        // An athlete cannot sign out others.
        $benceDevice = ['deviceId' => $all[2]['devices'][0]['id']];
        $this->ok('POST', 'devices', $benceDevice, $anna);
        $this->ok('GET', 'me', token: $bence);
        $this->ok('POST', 'devices', $benceDevice, $this->coach);
        $this->assertFails(401, 'unauthorized', 'GET', 'me', token: $bence);
    }

    public function testRemovingAnAccount(): void
    {
        $anna = $this->addAthlete('Anna');
        $token = $this->joinAs('anna', $anna);
        [$coachId, $annaId] = array_column($this->ok('GET', 'devices', token: $this->coach)['accounts'], 'id');

        $this->assertFails(403, 'forbidden', 'POST', 'devices', ['accountId' => $coachId], $token);
        $this->assertFails(403, 'forbidden', 'POST', 'devices', ['accountId' => $coachId], $this->coach);
        $this->ok('POST', 'devices', ['accountId' => $annaId], $this->coach);
        $this->assertFails(401, 'unauthorized', 'GET', 'me', token: $token);
        $this->assertFails(401, 'wrong_credentials', 'POST', 'login', self::credentials('anna'));
        $this->joinAs('anna', $anna);
    }

    public function testMigration(): void
    {
        $this->db->run('UPDATE {state} SET version = 0');
        $this->assertFails(503, 'migration_needed', 'GET', 'sync/pull', ['since' => '0'], $this->coach);
        $token = $this->ok('POST', 'login', self::credentials('edzo'))['token'];
        $this->ok('POST', 'migrate', token: $token);
        self::assertCount(1, $this->pull()['records']);
    }

    public function testUnknownRequests(): void
    {
        $this->assertFails(404, 'not_found', 'GET', 'login');
        $this->assertFails(404, 'not_found', 'GET', '');
        self::assertSame(1, $this->ok('GET', 'info')['api']);
    }
}
