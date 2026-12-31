using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace FamilyTrade.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class AddDislikeRules : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "dislike_rules",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    household_id = table.Column<Guid>(type: "uuid", nullable: false),
                    author_id = table.Column<Guid>(type: "uuid", nullable: false),
                    target_id = table.Column<Guid>(type: "uuid", nullable: false),
                    title = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    description = table.Column<string>(type: "character varying(1000)", maxLength: 1000, nullable: false),
                    penalty_price = table.Column<long>(type: "bigint", nullable: false),
                    violation_count = table.Column<int>(type: "integer", nullable: false),
                    version = table.Column<int>(type: "integer", nullable: false),
                    is_active = table.Column<bool>(type: "boolean", nullable: false),
                    created_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false),
                    updated_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_dislike_rules", x => x.id);
                    table.ForeignKey(
                        name: "FK_dislike_rules_households_household_id",
                        column: x => x.household_id,
                        principalTable: "households",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_dislike_rules_users_author_id",
                        column: x => x.author_id,
                        principalTable: "users",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_dislike_rules_users_target_id",
                        column: x => x.target_id,
                        principalTable: "users",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "rule_offers",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    rule_id = table.Column<Guid>(type: "uuid", nullable: false),
                    round_no = table.Column<int>(type: "integer", nullable: false),
                    proposer_id = table.Column<Guid>(type: "uuid", nullable: false),
                    amount = table.Column<long>(type: "bigint", nullable: false),
                    reason = table.Column<string>(type: "character varying(500)", maxLength: 500, nullable: false),
                    status = table.Column<string>(type: "text", nullable: false),
                    created_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false),
                    resolved_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_rule_offers", x => x.id);
                    table.ForeignKey(
                        name: "FK_rule_offers_dislike_rules_rule_id",
                        column: x => x.rule_id,
                        principalTable: "dislike_rules",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_rule_offers_users_proposer_id",
                        column: x => x.proposer_id,
                        principalTable: "users",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "rule_violations",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    household_id = table.Column<Guid>(type: "uuid", nullable: false),
                    rule_id = table.Column<Guid>(type: "uuid", nullable: false),
                    sequence_no = table.Column<int>(type: "integer", nullable: false),
                    penalty_price = table.Column<long>(type: "bigint", nullable: false),
                    status = table.Column<string>(type: "text", nullable: false),
                    version = table.Column<int>(type: "integer", nullable: false),
                    created_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false),
                    resolved_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_rule_violations", x => x.id);
                    table.ForeignKey(
                        name: "FK_rule_violations_dislike_rules_rule_id",
                        column: x => x.rule_id,
                        principalTable: "dislike_rules",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_dislike_rules_author_id",
                table: "dislike_rules",
                column: "author_id");

            migrationBuilder.CreateIndex(
                name: "IX_dislike_rules_household_id_is_active",
                table: "dislike_rules",
                columns: new[] { "household_id", "is_active" });

            migrationBuilder.CreateIndex(
                name: "IX_dislike_rules_target_id",
                table: "dislike_rules",
                column: "target_id");

            migrationBuilder.CreateIndex(
                name: "IX_rule_offers_proposer_id",
                table: "rule_offers",
                column: "proposer_id");

            migrationBuilder.CreateIndex(
                name: "ux_rule_offers_rule_pending",
                table: "rule_offers",
                column: "rule_id",
                unique: true,
                filter: "status = 'PENDING'");

            migrationBuilder.CreateIndex(
                name: "IX_rule_violations_household_id",
                table: "rule_violations",
                column: "household_id");

            migrationBuilder.CreateIndex(
                name: "IX_rule_violations_rule_id_sequence_no",
                table: "rule_violations",
                columns: new[] { "rule_id", "sequence_no" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "ux_rule_violations_rule_pending",
                table: "rule_violations",
                column: "rule_id",
                unique: true,
                filter: "status = 'PENDING'");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "rule_offers");

            migrationBuilder.DropTable(
                name: "rule_violations");

            migrationBuilder.DropTable(
                name: "dislike_rules");
        }
    }
}
