import { MigrationInterface, QueryRunner, TableForeignKey } from "typeorm";

export class Migration1777031928362 implements MigrationInterface {
  name = 'Migration1777031928362'

  public async up(queryRunner: QueryRunner): Promise<void> {

    // ✅ REVIEW TABLE FIXES
    if (await queryRunner.hasTable('review')) {
      await queryRunner.query(`ALTER TABLE \`review\` CHANGE \`Rating\` \`rating\` int NULL`);
      await queryRunner.query(`ALTER TABLE \`review\` CHANGE \`rating\` \`rating\` int NOT NULL`);
      await queryRunner.query(`ALTER TABLE \`review\` CHANGE \`productId\` \`productId\` int NULL`);
      await queryRunner.query(`ALTER TABLE \`review\` CHANGE \`userId\` \`userId\` int NULL`);
    }

    // ✅ AR SESSION TABLE
    if (!(await queryRunner.hasTable('ar_session'))) {
      await queryRunner.query(`
        CREATE TABLE \`ar_session\` (
          \`id\` int NOT NULL AUTO_INCREMENT,
          \`durationSeconds\` int NOT NULL DEFAULT 0,
          \`action\` varchar(255) NULL,
          \`createdAt\` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
          \`userId\` int NULL,
          \`productId\` int NULL,
          PRIMARY KEY (\`id\`)
        ) ENGINE=InnoDB
      `);
    }

    // ✅ WISHLIST TABLE
    if (!(await queryRunner.hasTable('wishlist'))) {
      await queryRunner.query(`
        CREATE TABLE \`wishlist\` (
          \`id\` int NOT NULL AUTO_INCREMENT,
          \`addedAt\` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
          \`userId\` int NULL,
          \`productId\` int NULL,
          UNIQUE INDEX \`IDX_2ca6e3d0bd9835eabd2668d515\` (\`userId\`, \`productId\`),
          PRIMARY KEY (\`id\`)
        ) ENGINE=InnoDB
      `);
    }

    // ✅ ORDERED PRODUCTS (JOIN TABLE)
    if (!(await queryRunner.hasTable('OrderedProducts'))) {
      await queryRunner.query(`
        CREATE TABLE \`OrderedProducts\` (
          \`orderDetailsId\` int NOT NULL,
          \`productsId\` int NOT NULL,
          PRIMARY KEY (\`orderDetailsId\`, \`productsId\`)
        ) ENGINE=InnoDB
      `);
    }

    // ✅ ADD STATUS COLUMN IF NOT EXISTS
    const orderTable = await queryRunner.getTable('order_details');
    if (orderTable && !orderTable.findColumnByName('status')) {
      await queryRunner.query(`
        ALTER TABLE \`order_details\`
        ADD \`status\` varchar(255) NOT NULL DEFAULT 'pending'
      `);
    }

    // ✅ SAFE ALTERS (NO CRASHES)
    await queryRunner.query(`ALTER TABLE \`category\` MODIFY \`image\` longblob NULL`);
    await queryRunner.query(`ALTER TABLE \`user\` MODIFY \`profilePic\` varchar(255) NULL`);
    await queryRunner.query(`ALTER TABLE \`user\` MODIFY \`address\` varchar(255) NULL`);
    await queryRunner.query(`ALTER TABLE \`user\` MODIFY \`accountType\` varchar(255) NOT NULL DEFAULT 'user'`);

    // ✅ UNIQUE EMAIL INDEX (SAFE)
    const userTable = await queryRunner.getTable('user');
    if (userTable && !userTable.indices.find(i => i.name === 'IDX_e12875dfb3b1d92d7d7c5377e2')) {
      await queryRunner.query(`CREATE UNIQUE INDEX \`IDX_e12875dfb3b1d92d7d7c5377e2\` ON \`user\` (\`email\`)`);
    }

    // ✅ FOREIGN KEYS (SAFE ADD)
    const wishlistTable = await queryRunner.getTable('wishlist');

    if (wishlistTable) {
      const hasUserFK = wishlistTable.foreignKeys.find(fk => fk.columnNames.includes('userId'));
      if (!hasUserFK) {
        await queryRunner.createForeignKey('wishlist', new TableForeignKey({
          columnNames: ['userId'],
          referencedTableName: 'user',
          referencedColumnNames: ['id'],
          onDelete: 'CASCADE'
        }));
      }

      const hasProductFK = wishlistTable.foreignKeys.find(fk => fk.columnNames.includes('productId'));
      if (!hasProductFK) {
        await queryRunner.createForeignKey('wishlist', new TableForeignKey({
          columnNames: ['productId'],
          referencedTableName: 'products',
          referencedColumnNames: ['id'],
          onDelete: 'CASCADE'
        }));
      }
    }

    // ✅ AR SESSION FOREIGN KEYS
    const arTable = await queryRunner.getTable('ar_session');
    if (arTable) {
      if (!arTable.foreignKeys.find(fk => fk.columnNames.includes('userId'))) {
        await queryRunner.createForeignKey('ar_session', new TableForeignKey({
          columnNames: ['userId'],
          referencedTableName: 'user',
          referencedColumnNames: ['id'],
          onDelete: 'CASCADE'
        }));
      }

      if (!arTable.foreignKeys.find(fk => fk.columnNames.includes('productId'))) {
        await queryRunner.createForeignKey('ar_session', new TableForeignKey({
          columnNames: ['productId'],
          referencedTableName: 'products',
          referencedColumnNames: ['id'],
          onDelete: 'CASCADE'
        }));
      }
    }
  }

  public async down(queryRunner: QueryRunner): Promise<void> {

    // ⚠️ SAFE ROLLBACK (NO CRASHES)
    if (await queryRunner.hasTable('wishlist')) {
      await queryRunner.dropTable('wishlist');
    }

    if (await queryRunner.hasTable('ar_session')) {
      await queryRunner.dropTable('ar_session');
    }

    if (await queryRunner.hasTable('OrderedProducts')) {
      await queryRunner.dropTable('OrderedProducts');
    }

    const orderTable = await queryRunner.getTable('order_details');
    if (orderTable?.findColumnByName('status')) {
      await queryRunner.query(`ALTER TABLE \`order_details\` DROP COLUMN \`status\``);
    }
  }
}